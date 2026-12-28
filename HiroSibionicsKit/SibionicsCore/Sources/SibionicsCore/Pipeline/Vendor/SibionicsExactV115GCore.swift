// GENERATED — do not edit.
// Source: Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsExactV115GCore.kt @ 86c81f7717610aa7d018043224697e6219020a94, sha256 4da19f96ec02bec41ccc6dac8ce34ee78a6107e7d4a9f4e080d242f215f05adb
// Translator: Scripts/port-vendor-cores.py v0.3

import Foundation

/**
* Managed port of the recovered Sibionics v1.1.5G conversion pipeline.
*
* The recovered conversion refreshes its correction output every five samples.
* Callers must feed every one-minute raw sample in ascending sensor-index order;
* the driver-facing wrapper turns those correction refreshes into one-minute
* readings with the same delta-carry behavior as the legacy driver.
*/

private let DEFAULT_DECODED_SENSITIVITY: Float = 1.27
private let SNAPSHOT_MAGIC: Int32 = 0x53494233
let FAMILY_V115G: Int32 = 115
private let SNAPSHOT_VERSION: Int32 = 3
/** Written by 1.1.x: identical except for the held stage terms. */
private let PRE_OBSERVATION_SNAPSHOT_VERSION: Int32 = 2
private let MAX_CLIP_SNAPSHOT_BYTES: Int32 = 8 &* 1024
private let COEFFICIENTS: [Float] = ([0.21298696100711823, -0.015606919303536415, -0.01163424551486969, -0.008672798052430153, -0.006465174723416567, -0.004819491412490606, -0.003592709545046091, -0.002678199438378215, -0.001996473176404834, -0.0014882767572999, -0.001109438482671976, -0.0008270304533652961, -0.00061650644056499, -0.0004595680220518261, -0.000342574407113716, -0.0002553566882852465, -0.00019033410353586078, -0.00014185499458108097, -0.00010570565791567788, -0.00007874405855545774, -0.00005862674879608676, -0.00004360516686574556, -0.000032373660360462964, -0.00002395601404714398, -0.00001762057945597917, -0.000012816693015338387, -0.000009126808436121792, -0.0000062302096921484926, -0.000003875128641084302, -0.0000018568666746432427] as [Float])
private func f32(_ value: Float) -> Float {
    return value
}
private func nativeRound(_ value: Float) -> Float {
    if (!(value).isFinite) { return Float.nan }
    var scaled: Float = value * 10
    if (value >= 4.2) { scaled += 0.5 }
    return Float(clampToInt32(scaled)) / 10
}
private func changeSensitivity(_ decoded: Float) -> Float {
    if (decoded < 0.8) {
        return 1.2000000476837158
    } else if (decoded > 2.5) {
        return 1.4500000476837158
    } else {
        return decoded * 0.92
    }
}

final class SibionicsExactV115GCore {
    private var decodedSensitivity: Float
    private var sensitivity: Float
    private var lastIg: Float
    private var ig: Float
    private var calibrationCompensation: Float
    private var abnormal: AbnormalJudgment
    private var correction: CurrentCorrection
    private var kalman: Kalman
    private var temperature: Temperature
    private var filters: Filters
    private var clip: SibionicsExactV115GClip
    private var esa: Esa
    private var deconvolution: Deconvolution
    private var temperatureUpCount: Int32
    private var temperatureDownCount: Int32
    private var temperatureUpSum: Float
    private var temperatureDownSum: Float
    private(set) var debug: DebugState?
    private(set) var latestChemicalSignal: SibionicsChemicalSignal?
    /**
    * Vendor sensor-state observation on the absolute glucose scale.
    *
    * The clip/ESA stage only runs every fifth minute, so its outputs are held
    * and re-applied to the minutes in between — the same convention the driver
    * already uses for the stock correction delta.
    */
    private(set) var latestSensorObservation: SibionicsSensorObservation?
    private var heldBase: Float
    private var heldEsaCompensation: Float
    private var hasStageState: Bool
    init(_ decodedSensitivity: Float = DEFAULT_DECODED_SENSITIVITY) {
        let __v_decodedSensitivity: Float
        __v_decodedSensitivity = decodedSensitivity
        let __v_sensitivity: Float
        __v_sensitivity = changeSensitivity(__v_decodedSensitivity)
        let __v_lastIg: Float
        __v_lastIg = 0
        let __v_ig: Float
        __v_ig = 0
        let __v_calibrationCompensation: Float
        __v_calibrationCompensation = 0
        let __v_abnormal: AbnormalJudgment
        __v_abnormal = AbnormalJudgment()
        let __v_correction: CurrentCorrection
        __v_correction = CurrentCorrection(__v_sensitivity)
        let __v_kalman: Kalman
        __v_kalman = Kalman()
        let __v_temperature: Temperature
        __v_temperature = Temperature()
        let __v_filters: Filters
        __v_filters = Filters()
        let __v_clip: SibionicsExactV115GClip
        __v_clip = SibionicsExactV115GClip()
        let __v_esa: Esa
        __v_esa = Esa()
        let __v_deconvolution: Deconvolution
        __v_deconvolution = Deconvolution()
        let __v_temperatureUpCount: Int32
        __v_temperatureUpCount = 0
        let __v_temperatureDownCount: Int32
        __v_temperatureDownCount = 0
        let __v_temperatureUpSum: Float
        __v_temperatureUpSum = 0
        let __v_temperatureDownSum: Float
        __v_temperatureDownSum = 0
        let __v_debug: DebugState?
        __v_debug = nil
        let __v_latestChemicalSignal: SibionicsChemicalSignal?
        __v_latestChemicalSignal = nil
        let __v_latestSensorObservation: SibionicsSensorObservation?
        __v_latestSensorObservation = nil
        let __v_heldBase: Float
        __v_heldBase = 0
        let __v_heldEsaCompensation: Float
        __v_heldEsaCompensation = 0
        let __v_hasStageState: Bool
        __v_hasStageState = false
        self.decodedSensitivity = __v_decodedSensitivity
        self.sensitivity = __v_sensitivity
        self.lastIg = __v_lastIg
        self.ig = __v_ig
        self.calibrationCompensation = __v_calibrationCompensation
        self.abnormal = __v_abnormal
        self.correction = __v_correction
        self.kalman = __v_kalman
        self.temperature = __v_temperature
        self.filters = __v_filters
        self.clip = __v_clip
        self.esa = __v_esa
        self.deconvolution = __v_deconvolution
        self.temperatureUpCount = __v_temperatureUpCount
        self.temperatureDownCount = __v_temperatureDownCount
        self.temperatureUpSum = __v_temperatureUpSum
        self.temperatureDownSum = __v_temperatureDownSum
        self.debug = __v_debug
        self.latestChemicalSignal = __v_latestChemicalSignal
        self.latestSensorObservation = __v_latestSensorObservation
        self.heldBase = __v_heldBase
        self.heldEsaCompensation = __v_heldEsaCompensation
        self.hasStageState = __v_hasStageState
    }
    struct DebugState {
        let flags: Int32
        let corrected: Float
        let kalman: Float
        let compensated: Float
        let base: Float
        let adjusted: Float
        let stageCount: Int32
        let sensitivity: Float
        let clipCompensation: Float
        let esa: Float
        let deconvolution: Float
        let display: Float
    }
    private final class Kalman {
        var state: Float = 0
        var previous: Float = 0
        var pMinus: Float = 0
        var gain: Float = 0
        var mn: Float = 1.2000000476837158
        var pn: Float = 0.5
        var ec: Float = 0.0001
        func update(_ measurement: Float, _ index: Int32) -> Float {
            let m: Float = f32(measurement)
            if (!(m).isFinite) { return state }
            if (index <= 1) { state = m; return m }
            pMinus = f32(ec + pn)
            gain = f32(pMinus / f32(pMinus + mn))
            let next: Float = f32(state + f32(gain * f32(m - state)))
            previous = state
            state = next
            ec = f32(pMinus * f32(1 - gain))
            return state
        }
    }
    private final class Temperature {
        private var buffer: [Float] = floatArray(10)
        var last: Float = 0
        var average: Float = 0
        var sumAverage: Float = 0
        var runningAverage: Float = 0
        func update(_ temperatureC: Float, _ value: Float, _ indexMinusOne: Int32) -> Float {
            var temperature: Float = f32(temperatureC)
            let input: Float = f32(value)
            if (temperature >= 42) { temperature = last }
            let old1: Float = buffer[Int(1)]
            let old9: Float = buffer[Int(9)]
            var total: Double = Double(old1) + Double(old9) + Double(temperature)
            for offset in (Int32(2) ... Int32(8)) {
                total += Double(buffer[Int(offset)])
            }
            var avg: Float = f32(Float((total / 10.0)))
            if (indexMinusOne < 9) { avg = temperature }
            buffer[Int(0)] = old1
            for offset in (Int32(1) ... Int32(8)) {
                buffer[Int(offset)] = buffer[Int(offset &+ 1)]
            }
            buffer[Int(9)] = old9
            buffer[Int(9)] = temperature
            last = avg
            average = avg
            sumAverage = f32(sumAverage + avg)
            runningAverage = f32(sumAverage / Float((indexMinusOne &+ 1)))
            let t: Double = Double(avg)
            let poly: Double = t * -0.03786363 + t * t * -0.7637396454811096 + Foundation.pow(t, 3.0) * 0.061271119862794876 + Foundation.pow(t, 4.0) * -0.0019132299348711967 + Foundation.pow(t, 5.0) * 0.00002677628435776569 + Foundation.pow(t, 6.0) * -0.00000013804908860493015 + 65.21018525
            return f32(input + f32(f32(input - 0.5) * f32(f32(34 - f32(Float(poly))) * 0.04)))
        }
        func writeTo(_ output: DataOutputStream) {
            buffer.forEach { it in output.writeFloat(it) }
            output.writeFloat(last)
            output.writeFloat(average)
            output.writeFloat(sumAverage)
            output.writeFloat(runningAverage)
        }
        func readFrom(_ input: DataInputStream) {
            (0 ..< Int32(buffer.count)).forEach { it in buffer[Int(it)] = input.readFloat() }
            last = input.readFloat()
            average = input.readFloat()
            sumAverage = input.readFloat()
            runningAverage = input.readFloat()
        }
    }
    private final class CurrentJudgment {
        var lastCurrent: Float = 0
        var abnormalFlag: Int32 = 0
        var previous: [Float] = floatArray(2)
        var variance: Float = 0
        var lastAbnormalFlag: Int32 = 0
        var maxCurrent: Float = 0
        func evaluate(_ current: Float, _ index: Int32) -> Int32 {
            var flag: Int32
            if (current > 70 && index < 60) {
                flag = 1
            } else {
                flag = 0
            }
            let mean: Double = (Double(previous[Int(1)]) + Double(current)) * 0.5
            let varianceValue: Double = (Foundation.pow((Double(previous[Int(1)]) - mean), 2.0) + Foundation.pow((Double(current) - mean), 2.0)) * 0.5
            abnormalFlag = flag
            lastCurrent = previous[Int(1)]
            previous[Int(1)] = current
            variance = Float(varianceValue)
            if ((abs(previous[Int(0)] - current) > 3.5 && varianceValue > 1.0 && index > 20 && flag == 0) || (current < 1 && index < 60) || (current <= 0.01 && index < 2880) || (current < 1 && index > 2879) || (lastAbnormalFlag == 1 && maxCurrent > 0 && index > 20 && maxCurrent < current)) { flag = 1; abnormalFlag = 1 }
            if ((maxCurrent < current && index > 20 && flag == 0) || (index < 21 && current < 10 && maxCurrent < current)) { maxCurrent = current }
            previous[Int(0)] = current
            lastAbnormalFlag = flag
            return flag
        }
        func writeTo(_ output: DataOutputStream) {
            output.writeFloat(lastCurrent)
            output.writeInt(abnormalFlag)
            previous.forEach { it in output.writeFloat(it) }
            output.writeFloat(variance)
            output.writeInt(lastAbnormalFlag)
            output.writeFloat(maxCurrent)
        }
        func readFrom(_ input: DataInputStream) {
            lastCurrent = input.readFloat()
            abnormalFlag = input.readInt()
            (0 ..< Int32(previous.count)).forEach { it in previous[Int(it)] = input.readFloat() }
            variance = input.readFloat()
            lastAbnormalFlag = input.readInt()
            maxCurrent = input.readFloat()
        }
    }
    private final class AbnormalJudgment {
        var flags: [Float] = floatArray(15)
        var zeroStreak: Int32 = 0
        let current: CurrentJudgment = CurrentJudgment()
        func evaluate(_ raw: Float, _ temperatureC: Float, _ index: Int32) -> Int32 {
            flags = arraycopy(flags, 1, 0, (Int32(flags.count) &- 1))
            flags[Int((Int32(flags.count) &- 1))] = Float(current.evaluate(raw, index))
            var count: Float = 0
            if (index > 14) { flags.forEach { it in if (it == 1) { count += 1 } } }
            if (raw == 0) {
                zeroStreak = zeroStreak &+ 1
            } else {
                zeroStreak = 0
            }
            var output: Int32
            if (temperatureC < 10) {
                output = 1
            } else if (temperatureC > 42) {
                output = 2
            } else {
                output = 0
            }
            if (zeroStreak >= 2) { output = (output | 0x10) }
            if (count >= 7) { output = (output | 0x20) }
            return output
        }
        func writeTo(_ output: DataOutputStream) {
            flags.forEach { it in output.writeFloat(it) }
            output.writeInt(zeroStreak)
            current.writeTo(output)
        }
        func readFrom(_ input: DataInputStream) {
            (0 ..< Int32(flags.count)).forEach { it in flags[Int(it)] = input.readFloat() }
            zeroStreak = input.readInt()
            current.readFrom(input)
        }
    }
    private final class CurrentCorrection {
        var sensitivity: Float
        var lastS: Float = 0
        var sFlag: Int32 = 0
        var previous2: Float = 0
        var previous1: Float = 0
        var current: Float = 0
        init(_ sensitivity: Float) {
            self.sensitivity = sensitivity
        }
        func update(_ previousCorrected: Float, _ rawValue: Float, _ index: Int32) -> Float {
            var raw: Float = f32(rawValue)
            let older: Float = previous1
            let previous: Float = current
            let reference: Float
            if (previousCorrected != 0) {
                reference = previousCorrected
            } else {
                reference = 1
            }
            previous2 = older
            previous1 = previous
            current = raw
            let threshold: Float = reference * 10
            if (index > 0 && (threshold < abs(raw - previous) || threshold < abs(raw - older))) {
                if (threshold < raw - previous || threshold < raw - older) {
                    raw = f32(previous + 1)
                } else {
                    if (raw - previous <= -threshold || raw - older <= -threshold) {
                        if (abs(raw - older) < 3) { current = older; return older }
                        raw = f32(previous - 1)
                    }
                }
                current = raw
            }
            return raw
        }
        func writeTo(_ output: DataOutputStream) {
            output.writeFloat(sensitivity)
            output.writeFloat(lastS)
            output.writeInt(sFlag)
            output.writeFloat(previous2)
            output.writeFloat(previous1)
            output.writeFloat(current)
        }
        func readFrom(_ input: DataInputStream) {
            sensitivity = input.readFloat()
            lastS = input.readFloat()
            sFlag = input.readInt()
            previous2 = input.readFloat()
            previous1 = input.readFloat()
            current = input.readFloat()
        }
    }
    private final class FilterStage {
        private var a: [Float]
        private var b: [Float]
        private var y: [Float] = floatArray(3)
        private var x: [Float] = floatArray(2)
        init(_ a: [Float], _ b: [Float]) {
            self.a = a
            self.b = b
        }
        func update(_ inputValue: Float, _ n: Int32) -> Float {
            let input: Float = f32(inputValue)
            if (n == 0) { y[Int(0)] = f32(b[Int(0)] * input); x[Int(0)] = input; return y[Int(0)] }
            if (n == 1) { y[Int(1)] = f32(f32(b[Int(0)] * input + b[Int(1)] * x[Int(0)]) - a[Int(1)] * y[Int(0)]); x[Int(1)] = input; return y[Int(1)] }
            y[Int(2)] = f32(b[Int(0)] * input + b[Int(1)] * x[Int(1)] + b[Int(2)] * x[Int(0)] - a[Int(1)] * y[Int(1)] - a[Int(2)] * y[Int(0)])
            let oldX1: Float = x[Int(1)]
            x[Int(1)] = input
            x[Int(0)] = oldX1
            y[Int(0)] = y[Int(1)]
            y[Int(1)] = y[Int(2)]
            return y[Int(2)]
        }
        func writeTo(_ output: DataOutputStream) {
            y.forEach { it in output.writeFloat(it) }
            x.forEach { it in output.writeFloat(it) }
        }
        func readFrom(_ input: DataInputStream) {
            (0 ..< Int32(y.count)).forEach { it in y[Int(it)] = input.readFloat() }
            (0 ..< Int32(x.count)).forEach { it in x[Int(it)] = input.readFloat() }
        }
    }
    private final class Filters {
        private var stages: [FilterStage] = [FilterStage(([1, 1.5610181093215942, 0.6413515210151672] as [Float]), ([0.8005924224853516, 1.6011848449707031, 0.8005924224853516] as [Float])), FilterStage(([1, -1.7786318063735962, 0.8008026480674744] as [Float]), ([0.005542720202356577, 0.011085440404713154, 0.005542720202356577] as [Float])), FilterStage(([1, -1.9644606113433838, 0.9650811553001404] as [Float]), ([0.00015515000268351287, 0.00031030000536702573, 0.00015515000268351287] as [Float])), FilterStage(([1, -1.8226948976516724, 0.8371816277503967] as [Float]), ([0.003621679963544011, 0.007243359927088022, 0.003621679963544011] as [Float])), FilterStage(([1, -1.5610181093215942, 0.6413515210151672] as [Float]), ([0.020083369687199593, 0.040166739374399185, 0.020083369687199593] as [Float]))]
        func update(_ adjusted: Float, _ index: Int32) -> [Float] {
            let n: Int32 = index / 5 &- 1
            return floatArray(Int32(stages.count)) { stage in stages[Int(stage)].update(adjusted, n) }
        }
        func writeTo(_ output: DataOutputStream) {
            return stages.forEach { it in it.writeTo(output) }
        }
        func readFrom(_ input: DataInputStream) {
            return stages.forEach { it in it.readFrom(input) }
        }
    }
    private final class Esa {
        private var buffer: [Float] = floatArray(5)
        /**
        * The additive sensor-state term ESA contributes, i.e. the mean of the
        * compensation history it holds. Equal to what [update] adds, so it can
        * be applied to off-stage minutes without re-running the stage.
        */
        func compensationMean() -> Float {
            return f32(buffer.reduce(0, +) / 5)
        }
        func update(_ current: Float, _ compensation: Float) -> Float {
            let f1: Float = buffer[Int(1)]
            let f2: Float = buffer[Int(2)]
            let f3: Float = buffer[Int(3)]
            let f4: Float = buffer[Int(4)]
            buffer[Int(0)] = f1
            buffer[Int(1)] = f2
            buffer[Int(2)] = f3
            buffer[Int(3)] = f4
            buffer[Int(4)] = compensation
            return f32(current + f32(f32(f1 + f2 + f3 + f4 + compensation) / 5))
        }
        func writeTo(_ output: DataOutputStream) {
            return buffer.forEach { it in output.writeFloat(it) }
        }
        func readFrom(_ input: DataInputStream) {
            return (0 ..< Int32(buffer.count)).forEach { it in buffer[Int(it)] = input.readFloat() }
        }
    }
    private final class Deconvolution {
        private var buffer: [Float] = floatArray(30)
        func update(_ value: Float) -> Float {
            let input: Float = f32(value)
            buffer = arraycopy(buffer, 1, 0, (Int32(buffer.count) &- 1))
            buffer[Int((Int32(buffer.count) &- 1))] = input
            if (input > 15 || input < 3.5) { return input }
            var accumulator: Float = 0
            (0 ..< Int32(COEFFICIENTS.count)).forEach { offset in accumulator = f32(accumulator + f32(buffer[Int((Int32(buffer.count) &- 1) &- offset)] * COEFFICIENTS[Int(offset)])) }
            return f32(accumulator * 6.7)
        }
        func writeTo(_ output: DataOutputStream) {
            return buffer.forEach { it in output.writeFloat(it) }
        }
        func readFrom(_ input: DataInputStream) {
            return (0 ..< Int32(buffer.count)).forEach { it in buffer[Int(it)] = input.readFloat() }
        }
    }
    func configure(_ decodedSensitivity: Float) {
        let normalized: Float = (takeIf(decodedSensitivity) { it in (it).isFinite } ?? DEFAULT_DECODED_SENSITIVITY)
        if (self.decodedSensitivity == normalized) { return }
        self.decodedSensitivity = normalized
        sensitivity = changeSensitivity(normalized)
        reset()
    }
    func reset() {
        sensitivity = changeSensitivity(decodedSensitivity)
        lastIg = 0
        ig = 0
        calibrationCompensation = 0
        abnormal = AbnormalJudgment()
        correction = CurrentCorrection(sensitivity)
        kalman = Kalman()
        temperature = Temperature()
        filters = Filters()
        clip = SibionicsExactV115GClip()
        esa = Esa()
        deconvolution = Deconvolution()
        temperatureUpCount = 0
        temperatureDownCount = 0
        temperatureUpSum = 0
        temperatureDownSum = 0
        debug = nil
        latestChemicalSignal = nil
        latestSensorObservation = nil
        heldBase = 0
        heldEsaCompensation = 0
        hasStageState = false
    }
    func process(_ rawMmol: Float, _ temperatureC: Float, _ index: Int32) -> Float? {
        if (!(rawMmol).isFinite || rawMmol <= 0) { latestChemicalSignal = nil; return nil }
        let indexMinusOne: Int32 = Swift.max(index &- 1, 0)
        let flags: Int32 = abnormal.evaluate(rawMmol, temperatureC, indexMinusOne)
        let corrected: Float = correction.update(sensitivity, rawMmol, indexMinusOne)
        if (((flags & 0x30)) != 0) { latestChemicalSignal = nil; return nil }
        let filtered: Float = kalman.update(corrected, index)
        let compensated: Float = temperature.update(temperatureC, filtered, indexMinusOne)
        latestChemicalSignal = SibionicsChemicalSignal(mmol: Swift.max((compensated / sensitivity), 0), qualityFlags: flags)
        publishSensorObservation(compensated, flags, index)
        lastIg = ig
        if (index % 5 != 0) { return nil }
        let averageMinus20: Float = temperature.average - 20
        let runningMinus20: Float = temperature.runningAverage - 20
        if (averageMinus20 - runningMinus20 > 0) {
            temperatureUpCount &+= 1
            temperatureUpSum += averageMinus20
        } else if (averageMinus20 - runningMinus20 < 0) {
            temperatureDownCount &+= 1
            temperatureDownSum += averageMinus20
        }
        let upAverage: Float
        if (temperatureUpCount > 0) {
            upAverage = temperatureUpSum / Float(temperatureUpCount)
        } else {
            upAverage = 0
        }
        let downAverage: Float
        if (temperatureDownCount > 0) {
            downAverage = temperatureDownSum / Float(temperatureDownCount)
        } else {
            downAverage = 0
        }
        let base: Float = adjustment(index, runningMinus20, downAverage)
        let initialSensitivity: Float = clip.initialSensitivity
        let activeSensitivity: Float = clip.activeSensitivity
        let adjusted: Float
        if (base < 0 && initialSensitivity * 0.95 > activeSensitivity) {
            adjusted = (compensated - 0.2) / sensitivity
        } else {
            adjusted = (compensated - base) / sensitivity
        }
        let outputFilters: [Float] = filters.update(adjusted, index)
        let stageCount: Int32 = index / 5 &- 1
        let clipResult: SibionicsExactV115GClipResult = clip.update(adjusted, outputFilters[Int(0)], outputFilters[Int(1)], outputFilters[Int(2)], outputFilters[Int(3)], outputFilters[Int(4)], runningMinus20, upAverage, downAverage, base, stageCount)
        sensitivity = clipResult.activeSensitivity
        let esaValue: Float = esa.update(adjusted, clipResult.compensationSize)
        // Capture the stage's absolute sensor-state terms before deconvolution
        // so the minutes between stages can reuse them, then republish this
        // minute's observation now that they are current.
        heldBase = base
        heldEsaCompensation = esa.compensationMean()
        hasStageState = true
        publishSensorObservation(compensated, flags, index)
        ig = deconvolution.update(esaValue)
        let display: Float = ig + calibrationCompensation
        debug = DebugState(flags: flags, corrected: corrected, kalman: filtered, compensated: compensated, base: base, adjusted: adjusted, stageCount: stageCount, sensitivity: sensitivity, clipCompensation: clipResult.compensationSize, esa: esaValue, deconvolution: ig, display: display)
        return nativeRound(Swift.max(display, 0))
    }
    /**
    * Rebuilds [latestSensorObservation] from the current front-end value and
    * the held stage terms.
    *
    * Before the first clip/ESA stage completes there is no sensor-state
    * compensation to apply, and the chemical signal on its own is not on the
    * absolute scale — so no observation is published rather than a
    * systematically low one.
    */
    private func publishSensorObservation(_ compensated: Float, _ flags: Int32, _ index: Int32) {
        if (!hasStageState || !(compensated).isFinite || sensitivity <= 0) { latestSensorObservation = nil; return }
        let adjusted: Float = (compensated - heldBase) / sensitivity
        let calibrated: Float = adjusted + heldEsaCompensation
        latestSensorObservation = SibionicsSensorObservation(calibratedMmol: calibrated, chemicalMmol: Swift.max((compensated / sensitivity), 0), sensorStateCompensationMmol: heldEsaCompensation, qualityFlags: flags, factorySensitivity: clip.initialSensitivity, activeSensitivity: sensitivity, sensorAgeMinutes: index, family: FAMILY_V115G)
    }
    func snapshot() -> ByteBuffer {
        let bytes = ByteArrayOutputStream()
        let output = DataOutputStream(bytes)
        output.writeInt(SNAPSHOT_MAGIC)
        output.writeInt(SNAPSHOT_VERSION)
        output.writeFloat(decodedSensitivity)
        output.writeFloat(sensitivity)
        output.writeFloat(lastIg)
        output.writeFloat(ig)
        output.writeFloat(calibrationCompensation)
        abnormal.writeTo(output)
        correction.writeTo(output)
        writeKalman(output)
        temperature.writeTo(output)
        filters.writeTo(output)
        esa.writeTo(output)
        deconvolution.writeTo(output)
        output.writeInt(temperatureUpCount)
        output.writeInt(temperatureDownCount)
        output.writeFloat(temperatureUpSum)
        output.writeFloat(temperatureDownSum)
        output.writeFloat(heldBase)
        output.writeFloat(heldEsaCompensation)
        output.writeBoolean(hasStageState)
        let clipState: ByteBuffer = clip.snapshot()
        output.writeInt(clipState.count)
        output.write(clipState)
        return bytes.toByteArray()
    }
    func restore(_ snapshot: ByteBuffer?) -> Bool {
        if (snapshot == nil || snapshot!.isEmpty) { return false }
        let input = DataInputStream(ByteArrayInputStream(snapshot!))
        if (input.readInt() != SNAPSHOT_MAGIC) { return false }
        let version: Int32 = input.readInt()
        if (version != SNAPSHOT_VERSION && version != PRE_OBSERVATION_SNAPSHOT_VERSION) { return false }
        if (Int32(bitPattern: (input.readFloat()).bitPattern) != Int32(bitPattern: (decodedSensitivity).bitPattern)) { return false }
        sensitivity = input.readFloat()
        lastIg = input.readFloat()
        ig = input.readFloat()
        calibrationCompensation = input.readFloat()
        abnormal.readFrom(input)
        correction.readFrom(input)
        readKalman(input)
        temperature.readFrom(input)
        filters.readFrom(input)
        esa.readFrom(input)
        deconvolution.readFrom(input)
        temperatureUpCount = input.readInt()
        temperatureDownCount = input.readInt()
        temperatureUpSum = input.readFloat()
        temperatureDownSum = input.readFloat()
        if (version == SNAPSHOT_VERSION) {
            heldBase = input.readFloat()
            heldEsaCompensation = input.readFloat()
            hasStageState = input.readBoolean()
        } else {
            // A 1.1.x checkpoint predates the held stage terms. They only feed
            // the sensor observation, never the stock output, and the next
            // correction stage writes them again; rejecting the checkpoint
            // for them forced a replay of the sensor's whole life.
            heldBase = 0
            heldEsaCompensation = 0
            hasStageState = false
        }
        let clipSize: Int32 = input.readInt()
        if (!((1 ... MAX_CLIP_SNAPSHOT_BYTES)).contains(clipSize)) { return false }
        let clipState: ByteBuffer = ByteBuffer(count: clipSize)
        input.readFully(clipState)
        if (input.available() != 0 || !clip.restore(clipState)) { return false }
        debug = nil
        latestSensorObservation = nil
        return true
    }
    private func writeKalman(_ output: DataOutputStream) {
        output.writeFloat(kalman.state)
        output.writeFloat(kalman.previous)
        output.writeFloat(kalman.pMinus)
        output.writeFloat(kalman.gain)
        output.writeFloat(kalman.mn)
        output.writeFloat(kalman.pn)
        output.writeFloat(kalman.ec)
    }
    private func readKalman(_ input: DataInputStream) {
        kalman.state = input.readFloat()
        kalman.previous = input.readFloat()
        kalman.pMinus = input.readFloat()
        kalman.gain = input.readFloat()
        kalman.mn = input.readFloat()
        kalman.pn = input.readFloat()
        kalman.ec = input.readFloat()
    }
    private func adjustment(_ index: Int32, _ temperatureRunningMinus20: Float, _ temperatureDownAverage: Float) -> Float {
        func clipFloat(_ absoluteOffset: Int32) -> Float {
            return clip.floatAt(absoluteOffset &- 0x26c)
        }
        func clipInt(_ absoluteOffset: Int32) -> Int32 {
            return clip.intAt(absoluteOffset &- 0x26c)
        }
        let stageCount: Int32 = index / 5 &- 1
        if (stageCount <= 4) { return 0.5 }
        if (index < 0x442) {
            if (clipFloat(0x3b0) >= 18.5) { return hotAdjustment(index, temperatureRunningMinus20, temperatureDownAverage) }
            let f4a0: Float = clipFloat(0x4a0)
            if (f4a0 >= 7.2 && (temperatureDownAverage >= 11 || f4a0 <= 7.8) && clipFloat(0x414) - f4a0 >= 0.8) { return 0.3 }
            let f444: Float = clipFloat(0x444)
            if (clipFloat(0x440) > 8.6 && (f444 > 9 || clipFloat(0x440) - f444 < 2) && clipFloat(0x498) > 10) { return 0.2 }
            if (temperatureDownAverage < 10.5 && f444 > 8.5) { return 0.3 }
            if (clipInt(0x468) == 1 && clipFloat(0x3e4) < 2.8) { return 0.5 }
            if (temperatureDownAverage < 11 && f4a0 <= 5) {
                let delta: Float
                if (temperatureRunningMinus20 < 9) {
                    delta = temperatureRunningMinus20 + 20 - 32.5
                } else if (temperatureRunningMinus20 < 10) {
                    delta = temperatureRunningMinus20 + 20 - 33.5
                } else if (temperatureRunningMinus20 < 11) {
                    delta = temperatureRunningMinus20 + 20 - 34.5
                } else if (temperatureRunningMinus20 < 15) {
                    delta = temperatureRunningMinus20 + 20 - 35
                } else {
                    return 0.3
                }
                return f32(delta * 0.2 + 0.3)
            }
            let delta: Float
            if (temperatureRunningMinus20 < 9) {
                delta = temperatureRunningMinus20 + 20 - 32
            } else if (temperatureRunningMinus20 < 10) {
                delta = temperatureRunningMinus20 + 20 - 33
            } else if (temperatureRunningMinus20 < 11) {
                delta = temperatureRunningMinus20 + 20 - 34
            } else if (temperatureRunningMinus20 < 12) {
                delta = temperatureRunningMinus20 + 20 - 32
            } else if (temperatureRunningMinus20 < 13) {
                delta = temperatureRunningMinus20 + 20 - 35
            } else if (temperatureRunningMinus20 < 14) {
                delta = temperatureRunningMinus20 + 20 - 36
            } else if (temperatureRunningMinus20 < 14.5) {
                delta = temperatureRunningMinus20 + 20 - 35
            } else if (temperatureRunningMinus20 < 15.5) {
                delta = temperatureRunningMinus20 + 20 - 36.5
            } else {
                return 0.3
            }
            return f32(delta * 0.2 + 0.3)
        }
        if (index < 0x1685) { return hotAdjustment(index, temperatureRunningMinus20, temperatureDownAverage) }
        let f444: Float = clipFloat(0x444)
        if (f444 >= 8.5) { return lateHighAdjustment(index, temperatureRunningMinus20, f444) }
        let delta: Float = clipFloat(0x3a8) - clipFloat(0x3dc)
        if (delta >= 1.2 || clipInt(0x47c) < 1) { return lateHighAdjustment(index, temperatureRunningMinus20, f444) }
        let denominator: Float = clipFloat(0x414) - clipFloat(0x4a0)
        let numerator: Float = clipFloat(0x49c) - clipFloat(0x414)
        let ratio: Float
        if (denominator != 0) {
            ratio = numerator / denominator
        } else {
            if (numerator < 0) {
                ratio = (-Float.infinity)
            } else {
                ratio = Float.infinity
            }
        }
        if (clipFloat(0x4b8) <= -0.31 && clipFloat(0x4b8) + clipFloat(0x4b4) >= -0.05 && ratio <= 1.3) { return lateHighAdjustment(index, temperatureRunningMinus20, f444) }
        if (clipFloat(0x4b4) >= 0.35) { return lateHighAdjustment(index, temperatureRunningMinus20, f444) }
        if ((f444 > 7 && clipFloat(0x3dc) < 3.9 && delta > 0.85 && clipFloat(0x440) > 7) || (clipFloat(0x4a0) > 5.5 && clipFloat(0x49c) < 8.5)) { return 0.3 }
        let temperatureDelta: Float
        if (temperatureRunningMinus20 < 9) {
            temperatureDelta = temperatureRunningMinus20 + 20 - 29.5
        } else {
            let __elvis1 = lateTemperatureDelta(temperatureRunningMinus20)
            if __elvis1 == nil {
                return 0
            }
            temperatureDelta = __elvis1!
        }
        return f32(temperatureDelta * 0.2 + 0.3)
    }
    private func hotAdjustment(_ index: Int32, _ temperatureRunningMinus20: Float, _ temperatureDownAverage: Float) -> Float {
        func clipFloat(_ absoluteOffset: Int32) -> Float {
            return clip.floatAt(absoluteOffset &- 0x26c)
        }
        func clipInt(_ absoluteOffset: Int32) -> Int32 {
            return clip.intAt(absoluteOffset &- 0x26c)
        }
        let f444: Float = clipFloat(0x444)
        if (clipFloat(0x440) > 8.6 && (f444 > 9 || clipFloat(0x440) - f444 < 2) && clipFloat(0x498) > 10) { return 0.2 }
        if (temperatureDownAverage < 10.5 && f444 > 8.5) { return 0.3 }
        let i468: Int32 = clipInt(0x468)
        if (i468 == 1 && clipFloat(0x3e4) < 2.8) { return 0.5 }
        if (index < 0x5a5) {
            if (f444 >= 9 || (i468 != 1 && temperatureDownAverage >= 11.5 && clipFloat(0x4a0) >= 5.3)) { return 0.3 }
            let delta: Float
            if (temperatureRunningMinus20 < 9) {
                delta = temperatureRunningMinus20 + 20 - 31.7
            } else if (temperatureRunningMinus20 < 10) {
                delta = temperatureRunningMinus20 + 20 - 32.7
            } else if (temperatureRunningMinus20 < 11) {
                delta = temperatureRunningMinus20 + 20 - 33.7
            } else if (temperatureRunningMinus20 < 12) {
                delta = temperatureRunningMinus20 + 20 - 34
            } else if (temperatureRunningMinus20 < 13) {
                delta = temperatureRunningMinus20 + 20 - 34.3
            } else if (temperatureRunningMinus20 < 14) {
                delta = temperatureRunningMinus20 + 20 - 34.7
            } else if (temperatureRunningMinus20 < 14.5) {
                delta = temperatureRunningMinus20 + 20 - 35
            } else if (temperatureRunningMinus20 < 15) {
                delta = temperatureRunningMinus20 + 20 - 35.2
            } else if (temperatureRunningMinus20 < 15.5) {
                delta = temperatureRunningMinus20 + 20 - 35.7
            } else {
                return 0
            }
            return f32(delta * 0.2 + 0.3)
        }
        if (clipFloat(0x4a0) >= 5.3) {
            if (i468 != 1) { return 0.3 }
            let f3f8: Float = clipFloat(0x3f8)
            if (f3f8 >= 42 && f3f8 < 72 && clipFloat(0x498) > 9.5) {
                if (f444 >= 9 || clipFloat(0x4e0) >= 3.9) { return 0.3 }
                let gap: Float = clipFloat(0x3c0) - clipFloat(0x3dc)
                if (clipFloat(0x3a8) - clipFloat(0x3c0) < 0.65 || gap > 1 || gap < 0.4) { return hotJoin(temperatureRunningMinus20) }
            }
            return 0.3
        }
        if (f444 >= 9 || (clipFloat(0x3c0) - clipFloat(0x3dc) <= 1 && clipFloat(0x3c0) - clipFloat(0x3dc) >= 0.4)) {
            if (i468 != 1) { return 0.3 }
            let f3f8: Float = clipFloat(0x3f8)
            if (f3f8 >= 42 && f3f8 < 72 && clipFloat(0x498) > 9.5) {
                if (f444 >= 9 || clipFloat(0x4e0) >= 3.9) { return 0.3 }
                let gap: Float = clipFloat(0x3c0) - clipFloat(0x3dc)
                if (clipFloat(0x3a8) - clipFloat(0x3c0) < 0.65 || gap > 1 || gap < 0.4) { return hotJoin(temperatureRunningMinus20) }
            }
            return 0.3
        }
        return hotJoin(temperatureRunningMinus20)
    }
    private func hotJoin(_ temperatureRunningMinus20: Float) -> Float {
        let delta: Float
        if (temperatureRunningMinus20 < 9) {
            delta = temperatureRunningMinus20 + 20 - 31.2
        } else if (temperatureRunningMinus20 < 10) {
            delta = temperatureRunningMinus20 + 20 - 32.2
        } else if (temperatureRunningMinus20 < 11) {
            delta = temperatureRunningMinus20 + 20 - 33.2
        } else if (temperatureRunningMinus20 < 12) {
            delta = temperatureRunningMinus20 + 20 - 33.7
        } else if (temperatureRunningMinus20 < 13) {
            delta = temperatureRunningMinus20 + 20 - 34.2
        } else if (temperatureRunningMinus20 < 14) {
            delta = temperatureRunningMinus20 + 20 - 34.7
        } else if (temperatureRunningMinus20 < 14.5) {
            delta = temperatureRunningMinus20 + 20 - 35
        } else if (temperatureRunningMinus20 < 15) {
            delta = temperatureRunningMinus20 + 20 - 35.2
        } else if (temperatureRunningMinus20 < 15.5) {
            delta = temperatureRunningMinus20 + 20 - 35.7
        } else {
            return 0
        }
        return f32(delta * 0.2 + 0.3)
    }
    private func lateHighAdjustment(_ index: Int32, _ temperatureRunningMinus20: Float, _ f444: Float) -> Float {
        func clipFloat(_ absoluteOffset: Int32) -> Float {
            return clip.floatAt(absoluteOffset &- 0x26c)
        }
        func clipInt(_ absoluteOffset: Int32) -> Int32 {
            return clip.intAt(absoluteOffset &- 0x26c)
        }
        if (clipInt(0x47c) == 1 && clipInt(0x4c0) == 1) {
            let f3dc: Float = clipFloat(0x3dc)
            if ((f3dc >= 3.9 || f444 <= 7 || clipFloat(0x3a8) - f3dc <= 0.85 || clipFloat(0x440) <= 7) && (f3dc >= 4.2 || f444 <= 7 || clipFloat(0x3a8) - f3dc <= 1.8 || clipFloat(0x440) <= 7)) {
                let delta: Float
                if (temperatureRunningMinus20 < 9) {
                    delta = temperatureRunningMinus20 + 20 - 29.5
                } else {
                    let __elvis2 = lateTemperatureDelta(temperatureRunningMinus20)
                    if __elvis2 == nil {
                        return 0
                    }
                    delta = __elvis2!
                }
                return f32(delta * 0.25 + 0.3)
            }
        } else {
            if ((clipFloat(0x4a0) < 4.1 && -0.3 < clipFloat(0x4b8) && clipFloat(0x4b4) < 0.3 && clipFloat(0x4b4) - abs(clipFloat(0x4b8)) < 0.03) || (index / 5 > 0xd81 && f444 < 8.5)) {
                if ((clipFloat(0x3dc) >= 3.9 || f444 <= 7 || clipFloat(0x3a8) - clipFloat(0x3dc) <= 0.85 || clipFloat(0x440) <= 7) && (clipInt(0x4c0) != 0 || clipFloat(0x4b8) >= -0.27) && (f444 >= 6 || clipFloat(0x4a0) <= 5 || clipFloat(0x3f8) <= 72)) {
                    if (temperatureRunningMinus20 < 9) { return f32((temperatureRunningMinus20 + 20 - 31) * 0.2 + 0.3) }
                    let delta: Float
                    let __elvis3 = lateTemperatureDelta(temperatureRunningMinus20)
                    if __elvis3 == nil {
                        return 0
                    }
                    delta = __elvis3!
                    return f32(delta * 0.2 + 0.3)
                }
            } else {
                if (clipInt(0x47c) < 1) {
                    if (clipInt(0x4c0) == 1) {
                        return 0.3
                    } else {
                        return 0.5
                    }
                }
            }
        }
        return 0.3
    }
    private func lateTemperatureDelta(_ temperatureRunningMinus20: Float) -> Float? {
        if (temperatureRunningMinus20 < 10) {
            return temperatureRunningMinus20 + 20 - 30.5
        } else if (temperatureRunningMinus20 < 11) {
            return temperatureRunningMinus20 + 20 - 31.5
        } else if (temperatureRunningMinus20 < 12) {
            return temperatureRunningMinus20 + 20 - 32.5
        } else if (temperatureRunningMinus20 < 13) {
            return temperatureRunningMinus20 + 20 - 33.5
        } else if (temperatureRunningMinus20 < 14) {
            return temperatureRunningMinus20 + 20 - 34
        } else if (temperatureRunningMinus20 < 14.5) {
            return temperatureRunningMinus20 + 20 - 34.5
        } else if (temperatureRunningMinus20 < 15) {
            return temperatureRunningMinus20 + 20 - 35
        } else if (temperatureRunningMinus20 < 15.5) {
            return temperatureRunningMinus20 + 20 - 36
        } else {
            return nil
        }
    }
}
