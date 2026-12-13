import ActivityKit
import SwiftUI
import WidgetKit

#if canImport(AlarmKit)
    import AlarmKit

    /// Renders the meal-time reminder countdown on the Lock Screen and in the Dynamic Island, driven by an
    /// AlarmKit `AlarmAttributes<MealTimeReminderMetadata>` alarm.
    @available(iOS 26.0, *) struct MealTimeReminderWidget: Widget {
        var body: some WidgetConfiguration {
            ActivityConfiguration(for: AlarmAttributes<MealTimeReminderMetadata>.self) { context in
                MealTimeReminderLockScreenView(context: context)
                    .padding()
                    .activityBackgroundTint(Color.black.opacity(0.55))
                    .widgetURL(context.isAlerting ? nil : URL(string: "Trio://"))
            } dynamicIsland: { context in
                DynamicIsland {
                    DynamicIslandExpandedRegion(.leading) {
                        Image(systemName: context.isPrivate ? "bell" : "fork.knife")
                            .foregroundStyle(context.attributes.tintColor)
                            .font(.title2)
                    }
                    DynamicIslandExpandedRegion(.trailing) {
                        MealTimeReminderCountdownText(context: context)
                            .font(.title2.monospacedDigit())
                            .foregroundStyle(context.attributes.tintColor)
                    }
                    DynamicIslandExpandedRegion(.bottom) {
                        Text(context.mealSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } compactLeading: {
                    Image(systemName: context.isPrivate ? "bell" : "fork.knife")
                        .foregroundStyle(context.attributes.tintColor)
                } compactTrailing: {
                    MealTimeReminderCountdownText(context: context)
                        .monospacedDigit()
                        .foregroundStyle(context.attributes.tintColor)
                } minimal: {
                    Image(systemName: context.isPrivate ? "bell" : "fork.knife")
                        .foregroundStyle(context.attributes.tintColor)
                }
                .keylineTint(context.attributes.tintColor)
                .widgetURL(context.isAlerting ? nil : URL(string: "Trio://"))
            }
        }
    }

    // MARK: - Lock Screen

    @available(iOS 26.0, *) private struct MealTimeReminderLockScreenView: View {
        let context: ActivityViewContext<AlarmAttributes<MealTimeReminderMetadata>>

        var body: some View {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: context.isPrivate ? "bell" : "fork.knife")
                    .font(.title)
                    .foregroundStyle(context.attributes.tintColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(context.isPrivate ? "Attention" : context.isAlerting ? "Time to eat" : "Meal-Time Reminder")
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    if !context.mealSummary.isEmpty {
                        Text(context.mealSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                MealTimeReminderCountdownText(context: context)
                    .font(.title.monospacedDigit())
                    .foregroundStyle(context.attributes.tintColor)
            }
        }
    }

    // MARK: - Countdown

    @available(iOS 26.0, *) private struct MealTimeReminderCountdownText: View {
        let context: ActivityViewContext<AlarmAttributes<MealTimeReminderMetadata>>

        var body: some View {
            switch context.state.mode {
            case let .countdown(countdown):
                // A late render can arrive after the fire date; `max` keeps the range valid.
                Text(timerInterval: Date.now ... max(Date.now, countdown.fireDate), countsDown: true)
                    .multilineTextAlignment(.trailing)
            case .paused:
                Text("Paused")
            case .alert:
                Text("Now")
            }
        }
    }

    // MARK: - Helpers

    @available(iOS 26.0, *)
    private extension ActivityViewContext<AlarmAttributes<MealTimeReminderMetadata>> {
        var isPrivate: Bool { attributes.metadata?.privateDisplay == true }

        var isAlerting: Bool {
            if case .alert = state.mode { return true }
            return false
        }

        var mealSummary: String {
            guard !isPrivate else { return "" }
            guard let metadata = attributes.metadata else { return "" }
            return MealTimeReminderSummary.compact(carbs: metadata.carbs, bolusAmount: metadata.bolusAmount)
        }
    }
#endif
