import Foundation
import LibreTransmitter
import Swinject

struct Calibration: JSON, Hashable, Identifiable {
    let x: Double
    let y: Double
    var date = Date()

    static let zero = Calibration(x: 0, y: 0)

    var id = UUID()
}

/// Only a committed Libre sample can supply its original (pre-calibration) value.
/// Kept in memory: if the original value is unavailable after restart we wait for a
/// new sample instead of feeding an already calibrated display value back into the fit.
struct LibreCalibrationReference {
    let date: Date
    let raw: Double

    init?(_ sample: BloodGlucose) {
        guard !sample.isSimulated, sample.mbg == nil, (sample.sgv ?? 0) > 0,
              (sample.noise ?? 0) < 3, let unfiltered = sample.unfiltered else { return nil }
        let raw = NSDecimalNumber(decimal: unfiltered).doubleValue
        guard raw.isFinite, raw > 0 else { return nil }
        self.raw = raw
        date = sample.dateString
    }

    func point(meter: Double, matching latestDate: Date, now: Date) -> Calibration? {
        guard meter.isFinite, meter > 0, abs(date.timeIntervalSince(latestDate)) < 0.001,
              (0.0 ... 1200.0).contains(now.timeIntervalSince(date)) else { return nil }
        return Calibration(x: raw, y: meter, date: now)
    }
}

protocol CalibrationService {
    var slope: Double { get }
    var intercept: Double { get }
    var calibrations: [Calibration] { get }

    func recordLibreSample(_ sample: BloodGlucose)
    func addCalibration(meter: Double, matching latestDate: Date) -> Bool
    func addCalibration(_ calibration: Calibration)
    func removeCalibration(_ calibration: Calibration)
    func removeAllCalibrations()
    func removeLast()

    func calibrate(value: Int) -> Double
}

final class BaseCalibrationService: CalibrationService, Injectable {
    private enum Config {
        static let minSlope = 0.8
        static let maxSlope = 1.25
        static let minIntercept = -100.0
        static let maxIntercept = 100.0
        static let maxValue = 500.0
        static let minValue = 0.0
    }

    @Injected() var storage: FileStorage!
    private let lock = NSRecursiveLock()
    private var reference: LibreCalibrationReference?
    private var points: [Calibration] = [] {
        didSet { storage.save(points, as: OpenAPS.Trio.calibrations) }
    }

    var calibrations: [Calibration] { lock.perform { points } }

    init(resolver: Resolver) {
        injectServices(resolver)
        points = storage.retrieve(OpenAPS.Trio.calibrations, as: [Calibration].self) ?? []
    }

    var slope: Double { Self.coefficients(calibrations).slope }
    var intercept: Double { Self.coefficients(calibrations).intercept }

    static func coefficients(_ points: [Calibration]) -> (slope: Double, intercept: Double) {
        guard let first = points.first else { return (1, 0) }
        let xs = points.map(\.x)
        let ys = points.map(\.y)
        let sum1 = average(multiply(xs, ys)) - average(xs) * average(ys)
        let sum2 = average(multiply(xs, xs)) - pow(average(xs), 2)
        // Legacy duplicate raw values have no slope. Retain the original single
        // calibration instead of passing a NaN into the output clamp.
        guard points.count >= 2, sum2 > 0, sum2.isFinite, sum1.isFinite else {
            let offset = first.y - first.x
            return (1, offset.isFinite ? min(max(offset, Config.minIntercept), Config.maxIntercept) : 0)
        }
        let slope = min(max(sum1 / sum2, Config.minSlope), Config.maxSlope)
        let intercept = average(ys) - slope * average(xs)
        guard slope.isFinite, intercept.isFinite else { return (1, 0) }
        return (slope, min(max(intercept, Config.minIntercept), Config.maxIntercept))
    }

    func calibrate(value: Int) -> Double {
        let fit = Self.coefficients(calibrations)
        return (fit.intercept + fit.slope * Double(value)).clamped(Config.minValue ... Config.maxValue)
    }

    func recordLibreSample(_ sample: BloodGlucose) {
        lock.perform {
            reference = LibreCalibrationReference(sample)
        }
    }

    func addCalibration(meter: Double, matching latestDate: Date) -> Bool {
        lock.perform {
            guard let point = reference?.point(meter: meter, matching: latestDate, now: Date()),
                  appendIfDistinct(point) else { return false }
            reference = nil
            return true
        }
    }

    private func appendIfDistinct(_ calibration: Calibration) -> Bool {
        guard calibration.x.isFinite, calibration.y.isFinite,
              !points.contains(where: { $0.x == calibration.x }) else { return false }
        points.append(calibration)
        return true
    }

    func addCalibration(_ calibration: Calibration) {
        lock.perform { _ = appendIfDistinct(calibration) }
    }

    func removeCalibration(_ calibration: Calibration) {
        lock.perform { points.removeAll { $0 == calibration } }
    }

    func removeAllCalibrations() {
        lock.perform {
            reference = nil
            points.removeAll()
        }
    }

    func removeLast() {
        lock.perform {
            if !points.isEmpty { points.removeLast() }
        }
    }

    private static func average(_ input: [Double]) -> Double {
        input.reduce(0, +) / Double(input.count)
    }

    private static func multiply(_ a: [Double], _ b: [Double]) -> [Double] {
        zip(a, b).map(*)
    }
}
