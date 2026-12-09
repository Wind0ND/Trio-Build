import Foundation

/// Display-only bounds for the currently visible time window; no glucose is rewritten.
enum HiroCompactChartPresentation {
    static func domain(glucose: [GlucoseStored], forecast: [(id: UUID, forecast: Forecast, forecastValue: ForecastValue)],
                       determinationDate: Date, start: Date, end: Date, now: Date,
                       lowGlucose: Decimal, units: GlucoseUnits) -> ClosedRange<Decimal> {
        let measured = glucose.compactMap { sample -> Double? in
            guard let date = sample.date, date >= start, date <= end else { return nil }
            return Double(sample.glucose)
        }
        let predicted = forecast.compactMap { entry -> Double? in
            let date = determinationDate.addingTimeInterval(Double(entry.forecastValue.index) * 300)
            guard date >= start, date <= end, date <= now.addingTimeInterval(2.5 * 3600) else { return nil }
            return Double(entry.forecastValue.value)
        }
        let values = (measured + predicted).filter { $0.isFinite && $0 >= 0 }
        let lower = Decimal(min(values.min() ?? 70, NSDecimalNumber(decimal: lowGlucose).doubleValue - 20) - 25)
        let upper = Decimal(HiroCompactChartPolicy.upperBound(maximumMgDL: values.max() ?? 200))
        return units == .mgdL ? lower ... upper : lower.asMmolL ... upper.asMmolL
    }
}
