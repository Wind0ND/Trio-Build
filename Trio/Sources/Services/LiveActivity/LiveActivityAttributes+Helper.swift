import Foundation
import PrivacyKit

extension UserDefaults {
    private enum Keys {
        static let liveActivityOrder = "liveActivityOrder"
    }

    func loadLiveActivityOrderFromUserDefaults() -> [LiveActivityAttributes.LiveActivityItem]? {
        if let itemStrings = stringArray(forKey: Keys.liveActivityOrder) {
            return itemStrings.map { string in
                if string == "" {
                    return .empty
                } else {
                    return LiveActivityAttributes.LiveActivityItem(rawValue: string) ?? .empty
                }
            }
        }
        return nil
    }
}

extension LiveActivityAttributes.SimpleViewStyle {
    init(settings: TrioSettings) {
        self.init(fontSize: settings.liveActivitySimpleFontSize)
    }
}

extension LiveActivityAttributes.ContentState {
    /// Privacy must take effect even while Core Data is loading or has no recent samples.
    static func privateFallback(
        previous: Self?, settings: TrioSettings,
        cover: Data? = UserDefaults.standard.data(forKey: PrivacyPreference.coverKey),
        coverSeed: Int = UserDefaults.standard.integer(forKey: PrivacyPreference.coverSeedKey)
    ) -> Self {
        let coverMode = PrivacyCoverMode.stored()
        let resolvedCover: Data? = coverMode == .photo ? cover : nil
        let resolvedPreset = PrivacyCoverMode.resolvedPreset(
            mode: coverMode,
            selected: PrivacyCoverMode.storedPreset(),
            seed: coverSeed
        )
        // A public chart no longer carries manual provenance. Wait for an accepted CGM snapshot.
        let readings: [PrivacyReading] = []
        let coverBrightness = PrivacyPreference.storedCoverBrightness()
        let snapshot = previous?.privacy?
            .replacingCover(resolvedCover)
            .replacingCoverPreset(resolvedPreset)
            .replacingCoverBrightness(coverBrightness)
            .replacingAppearance(
                meterStyle: .stored(),
                colorMode: .stored(),
                showBaseline: PrivacyPreference.showBaseline,
                palettePreset: .stored(),
                tunedSaturation: PrivacyPreference.storedSaturation(),
                tunedBrightness: PrivacyPreference.storedBrightness()
            )
            ?? PrivacyActivityState(
                readings: readings, now: Date(), palette: .stored(),
                cover: resolvedCover,
                meterStyle: .stored(),
                colorMode: .stored(),
                showBaseline: PrivacyPreference.showBaseline,
                coverPreset: resolvedPreset,
                coverBrightness: coverBrightness
            )
        let empty = LiveActivityAttributes.ContentAdditionalState(
            chart: [], rotationDegrees: 0, cob: 0, iob: 0, tdd: 0,
            isOverrideActive: false, overrideName: "", overrideDate: .distantPast, overrideDuration: 0, overrideTarget: 0,
            isTempTargetActive: false, tempTargetName: "", tempTargetDate: .distantPast, tempTargetDuration: 0, tempTargetTarget: 0,
            widgetItems: [], minForecast: [], maxForecast: [], forecastLines: [], forecastDisplayType: ""
        )
        return Self(
            unit: "", bg: "", glucose: nil, direction: nil, change: "", date: nil,
            highGlucose: 180, lowGlucose: 70, target: 100, glucoseColorScheme: "",
            useDetailedViewIOS: false, useDetailedViewWatchOS: false,
            simpleViewStyle: .init(settings: settings), detailedViewState: empty,
            isInitialState: false, privacy: snapshot, glucoseMeasuredAt: snapshot.measuredAt
        )
    }

    static func calculateChange(chart: [GlucoseData], units: GlucoseUnits) -> String {
        guard chart.count >= 2 else { return "" }

        let lastGlucose = Decimal(chart.first?.glucose ?? 0)
        let secondLastGlucose = Decimal(chart.dropFirst().first?.glucose ?? 0)
        return (lastGlucose - secondLastGlucose).formattedDelta(for: units)
    }

    static func downsampledChart(
        _ chart: [GlucoseData],
        maxPoints: Int = 54,
        bucketSeconds: TimeInterval = 300
    ) -> [LiveActivityAttributes.ChartItem] {
        guard let latest = chart.first, maxPoints > 0 else { return [] }
        let sorted = chart.sorted { $0.date > $1.date }
        var result: [LiveActivityAttributes.ChartItem] = []
        result.reserveCapacity(min(sorted.count, maxPoints))
        var lastKeptDate: Date?
        for sample in sorted {
            if let lastKeptDate, lastKeptDate.timeIntervalSince(sample.date) < bucketSeconds {
                continue
            }
            result.append(LiveActivityAttributes.ChartItem(value: Decimal(sample.glucose), date: sample.date))
            lastKeptDate = sample.date
            if result.count >= maxPoints {
                break
            }
        }
        if result.isEmpty {
            result.append(LiveActivityAttributes.ChartItem(value: Decimal(latest.glucose), date: latest.date))
        }
        return result
    }

    func fittedForActivityKit(maxBytes: Int = 3400) -> Self {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(self), encoded.count <= maxBytes {
            return self
        }

        func trimmed(chartLimit: Int, forecastLimit: Int, keepLines: Bool) -> Self {
            let trimmedAdditional = LiveActivityAttributes.ContentAdditionalState(
                chart: chartLimit > 0 ? Array(detailedViewState.chart.prefix(chartLimit)) : [],
                rotationDegrees: detailedViewState.rotationDegrees,
                cob: detailedViewState.cob,
                iob: detailedViewState.iob,
                tdd: detailedViewState.tdd,
                isOverrideActive: detailedViewState.isOverrideActive,
                overrideName: detailedViewState.overrideName,
                overrideDate: detailedViewState.overrideDate,
                overrideDuration: detailedViewState.overrideDuration,
                overrideTarget: detailedViewState.overrideTarget,
                isTempTargetActive: detailedViewState.isTempTargetActive,
                tempTargetName: detailedViewState.tempTargetName,
                tempTargetDate: detailedViewState.tempTargetDate,
                tempTargetDuration: detailedViewState.tempTargetDuration,
                tempTargetTarget: detailedViewState.tempTargetTarget,
                widgetItems: detailedViewState.widgetItems,
                minForecast: forecastLimit > 0 ? Array(detailedViewState.minForecast.prefix(forecastLimit)) : [],
                maxForecast: forecastLimit > 0 ? Array(detailedViewState.maxForecast.prefix(forecastLimit)) : [],
                forecastLines: keepLines ? detailedViewState.forecastLines : [],
                forecastDisplayType: detailedViewState.forecastDisplayType
            )
            return Self(
                unit: unit,
                bg: bg,
                glucose: glucose,
                direction: direction,
                change: change,
                date: date,
                highGlucose: highGlucose,
                lowGlucose: lowGlucose,
                target: target,
                glucoseColorScheme: glucoseColorScheme,
                useDetailedViewIOS: useDetailedViewIOS,
                useDetailedViewWatchOS: useDetailedViewWatchOS,
                simpleViewStyle: simpleViewStyle,
                detailedViewState: trimmedAdditional,
                isInitialState: isInitialState,
                privacy: privacy,
                glucoseMeasuredAt: glucoseMeasuredAt
            )
        }

        let stages: [(chart: Int, forecast: Int, lines: Bool)] = [
            (detailedViewState.chart.count, 12, false),
            (36, 12, false),
            (18, 0, false),
            (0, 0, false)
        ]
        var candidate = self
        for stage in stages {
            candidate = trimmed(chartLimit: stage.chart, forecastLimit: stage.forecast, keepLines: stage.lines)
            if let encoded = try? encoder.encode(candidate), encoded.count <= maxBytes {
                return candidate
            }
        }
        return candidate
    }

    init(
        new bg: GlucoseData,
        prev _: GlucoseData?,
        units: GlucoseUnits,
        chart: [GlucoseData],
        settings: TrioSettings,
        determination: DeterminationData?,
        iob: Decimal?,
        override: OverrideData?,
        tempTarget: TempTargetData?,
        widgetItems: [LiveActivityAttributes.LiveActivityItem]?,
        privateDisplay: Bool = PrivacyPreference.displayEnabled,
        privateCover: Data? = UserDefaults.standard.data(forKey: PrivacyPreference.coverKey),
        privateRecoveredAt: Date? = nil,
        privateCoverSeed: Int = UserDefaults.standard.integer(forKey: PrivacyPreference.coverSeedKey)
    ) {
        let now = Date()
        let horizon = now.addingTimeInterval(BaseGlucoseStorage.maxFutureClockSkew)
        let privateReadings = chart.filter { !$0.isManual && $0.glucose > 0 && $0.date <= horizon }
        let privacyNow = max(now, min(horizon, privateReadings.map(\.date).max() ?? now))
        let coverMode = PrivacyCoverMode.stored()
        let resolvedCoverPreset = PrivacyCoverMode.resolvedPreset(
            mode: coverMode,
            selected: PrivacyCoverMode.storedPreset(),
            seed: privateCoverSeed
        )
        let resolvedCoverData: Data? = coverMode == .photo ? privateCover : nil
        let privateSnapshot = privateDisplay ? PrivacyActivityState(
            readings: privateReadings.map { PrivacyReading(mgDL: Double($0.glucose), date: $0.date) },
            now: privacyNow, palette: .stored(), cover: resolvedCoverData,
            recoveredAt: privateReadings.first?.date == bg.date ? privateRecoveredAt : nil,
            meterStyle: .stored(),
            colorMode: .stored(),
            showBaseline: PrivacyPreference.showBaseline,
            coverPreset: resolvedCoverPreset,
            coverBrightness: PrivacyPreference.storedCoverBrightness()
        ) : nil
        let glucose = bg.glucose
        let formattedBG = glucose.formatted(for: units)
        var rotationDegrees = 0.0

        switch bg.direction {
        case .doubleUp,
             .singleUp,
             .tripleUp:
            rotationDegrees = -90
        case .fortyFiveUp:
            rotationDegrees = -45
        case .flat:
            rotationDegrees = 0
        case .fortyFiveDown:
            rotationDegrees = 45
        case .doubleDown,
             .singleDown,
             .tripleDown:
            rotationDegrees = 90
        case nil,
             .notComputable,
             .rateOutOfRange:
            rotationDegrees = 0
        default:
            rotationDegrees = 0
        }

        let trendString = bg.direction?.symbol as? String
        let change = Self.calculateChange(chart: chart, units: units)

        let needsChart = !privateDisplay && (settings.lockScreenView == .detailed || settings.smartStackView == .detailed)
        let detailedState = LiveActivityAttributes.ContentAdditionalState(
            chart: needsChart ? Self.downsampledChart(chart) : [],
            rotationDegrees: privateDisplay ? 0 : rotationDegrees,
            cob: privateDisplay ? 0 : Decimal(determination?.cob ?? 0),
            iob: privateDisplay ? 0 : (iob ?? 0 as Decimal),
            tdd: privateDisplay ? 0 : (determination?.tdd ?? 0 as Decimal),
            isOverrideActive: privateDisplay ? false : (override?.isActive ?? false),
            overrideName: privateDisplay ? "" : (override?.overrideName ?? "Override"),
            overrideDate: privateDisplay ? .distantPast : (override?.date ?? .distantPast),
            overrideDuration: privateDisplay ? 0 : (override?.duration ?? 0),
            overrideTarget: privateDisplay ? 0 : (override?.target ?? 0),
            isTempTargetActive: privateDisplay ? false : (tempTarget?.isActive ?? false),
            tempTargetName: privateDisplay ? "" : (tempTarget?.tempTargetName ?? "Temp Target"),
            tempTargetDate: privateDisplay ? .distantPast : (tempTarget?.date ?? .distantPast),
            tempTargetDuration: privateDisplay ? 0 : (tempTarget?.duration ?? 0),
            tempTargetTarget: privateDisplay ? 0 : (tempTarget?.target ?? 0),
            widgetItems: widgetItems ?? [], // set empty array here to silence compiler; this can never be nil
            minForecast: needsChart && settings.displayGlucoseForecasts && settings.forecastDisplayType == .cone
                ? (determination?.minForecast ?? []) : [],
            maxForecast: needsChart && settings.displayGlucoseForecasts && settings.forecastDisplayType == .cone
                ? (determination?.maxForecast ?? []) : [],
            forecastLines: needsChart && settings.displayGlucoseForecasts && settings.forecastDisplayType == .lines
                ? (determination?.forecastLines ?? [])
                .map { LiveActivityAttributes.ForecastLine(type: $0.type, values: $0.values) }
                : [],
            forecastDisplayType: settings.forecastDisplayType.rawValue
        )

        self.init(
            unit: privateDisplay ? "" : settings.units.rawValue,
            bg: privateDisplay ? "" : formattedBG,
            glucose: privateDisplay ? nil : Decimal(glucose),
            direction: privateDisplay ? nil : trendString,
            change: privateDisplay ? "" : change,
            date: privateDisplay ? nil : (determination?.date ?? bg.date),
            highGlucose: settings.high,
            lowGlucose: settings.low,
            target: privateDisplay ? 100 : (determination?.target ?? 100 as Decimal),
            glucoseColorScheme: settings.glucoseColorScheme.rawValue,
            useDetailedViewIOS: settings.lockScreenView == .detailed,
            useDetailedViewWatchOS: settings.smartStackView == .detailed,
            simpleViewStyle: LiveActivityAttributes.SimpleViewStyle(settings: settings),
            detailedViewState: detailedState,
            isInitialState: false,
            privacy: privateSnapshot,
            glucoseMeasuredAt: privateDisplay ? privateSnapshot?.measuredAt : bg.date
        )
    }
}
