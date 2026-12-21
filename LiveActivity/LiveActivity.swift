import ActivityKit
import PrivacyKit
import SwiftUI
import WidgetKit

struct LiveActivity: Widget {
    var body: some WidgetConfiguration {
        let configuration = ActivityConfiguration(for: LiveActivityAttributes.self) { context in
            LiveActivityView(context: context)
                .addIsWatchOS()
                .widgetURL(URL(string: "Trio://"))
        } dynamicIsland: { context in
            let hasStaticColorScheme = context.state.glucoseColorScheme == "staticColor"
            let glucoseColor = context.state.privacy?.color.swiftUIColor ?? context.state.glucoseColor

            let island = DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    if let privacy = context.state.privacy {
                        PrivacyCoverView(data: privacy.cover, preset: privacy.resolvedCoverPreset, size: 32)
                            .frame(width: 34, height: 34)
                    } else {
                    LiveActivityExpandedLeadingView(
                        context: context,
                        glucoseColor: glucoseColor
                    )
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if let privacy = context.state.privacy {
                        let isStale = context.isStale || privacy.isStale(at: Date())
                        Circle()
                            .fill(isStale ? Color.secondary.opacity(0.45) : privacy.color.swiftUIColor)
                            .frame(width: 8, height: 8)
                            .padding(.trailing, 4)
                            .accessibilityHidden(true)
                    } else {
                    LiveActivityExpandedTrailingView(
                        context: context,
                        glucoseColor: hasStaticColorScheme ? .primary : glucoseColor
                    )
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let privacy = context.state.privacy {
                        PrivacyWaveformView(
                            state: privacy,
                            stale: context.isStale || privacy.isStale(at: Date()),
                            height: 38,
                            presentation: .wide
                        )
                        .padding(.horizontal, 4)
                        .padding(.bottom, 2)
                    } else {
                        LiveActivityExpandedBottomView(context: context)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    if context.state.privacy == nil {
                        LiveActivityExpandedCenterView(context: context)
                    } else {
                        EmptyView()
                    }
                }
            } compactLeading: {
                if let privacy = context.state.privacy {
                    PrivacyCoverView(data: privacy.cover, preset: privacy.resolvedCoverPreset, size: 20)
                        .frame(width: 22, height: 22)
                } else {
                LiveActivityCompactLeadingView(
                    context: context,
                    glucoseColor: glucoseColor
                )
                }
            } compactTrailing: {
                if let privacy = context.state.privacy {
                    PrivacyWaveformView(state: privacy, stale: context.isStale || privacy.isStale(at: Date()), presentation: .compact)
                        .frame(width: 24, height: 22)
                } else {
                LiveActivityCompactTrailingView(
                    context: context,
                    glucoseColor: hasStaticColorScheme ? .primary : glucoseColor
                )
                }
            } minimal: {
                if let privacy = context.state.privacy {
                    PrivacyWaveformView(state: privacy, stale: context.isStale || privacy.isStale(at: Date()), presentation: .minimal)
                        .frame(width: 16, height: 16)
                } else {
                LiveActivityMinimalView(
                    context: context,
                    glucoseColor: glucoseColor
                )
                }
            }
            .widgetURL(URL(string: "Trio://"))
            .keylineTint(glucoseColor)

            if context.state.privacy != nil {
                return island
            } else {
                return island
                    .contentMargins(.horizontal, 0, for: .minimal)
            }
        }

        if #available(iOS 18.0, *) {
            return configuration.supplementalActivityFamilies([.small])
        } else {
            return configuration
        }
    }
}

// Mock structure to replace GlucoseData
struct MockGlucoseData {
    var glucose: Int
    var date: Date
    var direction: String? // You can refine this based on your expected data
}

private extension LiveActivityAttributes {
    static var preview: LiveActivityAttributes {
        LiveActivityAttributes(startDate: Date())
    }
}

private extension LiveActivityAttributes.ContentState {
    static var chartData: [MockGlucoseData] = [
        MockGlucoseData(
            glucose: 120,
            date: Date().addingTimeInterval(-600),
            direction: "flat"
        ),
        MockGlucoseData(
            glucose: 125,
            date: Date().addingTimeInterval(-300),
            direction: "flat"
        ),
        MockGlucoseData(glucose: 130, date: Date(), direction: "flat")
    ]

    static var detailedViewState =
        LiveActivityAttributes.ContentAdditionalState(
            chart: chartData.map {
                LiveActivityAttributes.ChartItem(value: Decimal($0.glucose), date: $0.date)
            },
            rotationDegrees: 0,
            cob: 20,
            iob: 1.5,
            tdd: 43.21,
            isOverrideActive: false,
            overrideName: "Exercise",
            overrideDate: Date().addingTimeInterval(-3600),
            overrideDuration: 120,
            overrideTarget: 150,
            isTempTargetActive: false,
            tempTargetName: "Temp Target",
            tempTargetDate: Date().addingTimeInterval(-1800),
            tempTargetDuration: 60,
            tempTargetTarget: 120,
            widgetItems: LiveActivityAttributes.LiveActivityItem.defaultItems,
            minForecast: [],
            maxForecast: [],
            forecastLines: [],
            forecastDisplayType: "cone"
        )

    // 0 is the widest digit. Use this to get an upper bound on text width.

    // Use mmol/l notation with decimal point as well for the same reason, it uses up to 4 characters, while mg/dl uses up to 3
    static var testWide: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "→",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testVeryWide: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "↑↑",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testSuperWide: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "↑↑↑",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    // 2 characters for BG, 1 character for change is the minimum that will be shown
    static var testNarrow: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00",
            glucose: nil,
            direction: "↑",
            change: "+0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testMedium: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "000",
            glucose: nil,
            direction: "↗︎",
            change: "+00",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testExpired: LiveActivityAttributes.ContentState {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "--",
            glucose: nil,
            direction: nil,
            change: "--",
            date: Date().addingTimeInterval(-60 * 60),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: false,
            useDetailedViewWatchOS: false,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testWideDetailed: LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "→",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testVeryWideDetailed:
        LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "↑↑",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testSuperWideDetailed:
        LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00.0",
            glucose: nil,
            direction: "↑↑↑",
            change: "+0.0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    // 2 characters for BG, 1 character for change is the minimum that will be shown
    static var testNarrowDetailed:
        LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "00",
            glucose: nil,
            direction: "↑",
            change: "+0",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testMediumDetailed:
        LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "000",
            glucose: nil,
            direction: "↗︎",
            change: "+00",
            date: Date(),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }

    static var testExpiredDetailed:
        LiveActivityAttributes.ContentState
    {
        LiveActivityAttributes.ContentState(
            unit: "mg/dL",
            bg: "--",
            glucose: nil,
            direction: nil,
            change: "--",
            date: Date().addingTimeInterval(-60 * 60),
            highGlucose: 180,
            lowGlucose: 70,
            target: 100,
            glucoseColorScheme: "staticColor",
            useDetailedViewIOS: true,
            useDetailedViewWatchOS: true,
            simpleViewStyle: .default,
            detailedViewState: detailedViewState,
            isInitialState: false
        )
    }
}

@available(iOS 17.0, iOSApplicationExtension 17.0, *)
#Preview("Simple", as: .content, using: LiveActivityAttributes.preview) {
    LiveActivity()
} contentStates: {
    LiveActivityAttributes.ContentState.testSuperWide
    LiveActivityAttributes.ContentState.testVeryWide
    LiveActivityAttributes.ContentState.testWide
    LiveActivityAttributes.ContentState.testMedium
    LiveActivityAttributes.ContentState.testNarrow
    LiveActivityAttributes.ContentState.testExpired
}

@available(iOS 17.0, iOSApplicationExtension 17.0, *)
#Preview("Detailed", as: .content, using: LiveActivityAttributes.preview) {
    LiveActivity()
} contentStates: {
    LiveActivityAttributes.ContentState.testSuperWideDetailed
    LiveActivityAttributes.ContentState.testVeryWideDetailed
    LiveActivityAttributes.ContentState.testWideDetailed
    LiveActivityAttributes.ContentState.testMediumDetailed
    LiveActivityAttributes.ContentState.testNarrowDetailed
    LiveActivityAttributes.ContentState.testExpiredDetailed
}
