import SwiftUI
import Swinject

/// Shared "Snooze All" sheet. Used from Notifications settings and the home
/// glucose long-press. Wraps `TrioAlertManager.applySnooze` directly — no
/// router / module hop.
struct SnoozeAlertsSheetView: View {
    let resolver: Resolver
    @Binding var isPresented: Bool

    @State private var snoozeUntilDate: Date = .distantPast
    @State private var quietUntilDate: Date? = HiroQuietMode.shared.untilDate()

    @Environment(\.colorScheme) var colorScheme
    @Environment(AppState.self) var appState

    var body: some View {
        NavigationStack {
            List {
                if let quietUntil = quietUntilDate, quietUntil > Date() {
                    Section {
                        HStack {
                            Image(systemName: "moon.circle.fill").foregroundStyle(.indigo)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Emergency Quiet Mode")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.indigo)
                                Text(String(
                                    format: String(localized: "Silencing all alerts until %@"),
                                    quietUntil.formatted(.timeOfDay)
                                ))
                                .font(.headline)
                            }
                            Spacer()
                            Button("End", role: .destructive) {
                                endQuietMode()
                            }
                            .buttonStyle(.bordered)
                        }
                        .listRowBackground(Color.chart)
                    }
                }
                if snoozeUntilDate > Date() {
                    Section {
                        HStack {
                            Image(systemName: "moon.zzz.fill").foregroundStyle(.tint)
                            Text(String(
                                format: String(localized: "Snoozed until %@"),
                                snoozeUntilDate.formatted(.timeOfDay)
                            ))
                                .font(.headline)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            endSnoozeAction
                        }
                        .listRowBackground(Color.chart)
                    } footer: {
                        HStack {
                            Image(systemName: "hand.draw.fill").foregroundStyle(.primary)
                            Text("Swipe left to end snooze.")
                        }
                    }
                }
                Section(footer: Text(
                    "Pick a duration to mute every Trio alarm. Critical alerts (e.g. occlusion, urgent low) still pierce the snooze."
                )) {
                    ForEach(NotificationResponseAction.allCases.filter { $0 != .configuredStop }, id: \.self) { action in
                        Button {
                            applySnooze(action.duration)
                        } label: {
                            HStack {
                                Text(action.localizedTitle).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                                    .font(.footnote)
                            }
                        }
                    }
                }.listRowBackground(Color.chart)

                Section {
                    NavigationLink {
                        HiroQuietModeView(resolver: resolver)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "moon.circle.fill")
                                .foregroundStyle(.indigo)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Emergency Quiet Mode")
                                    .foregroundStyle(.primary)
                                Text("Silence critical & all alerts for exams or meetings")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .listRowBackground(Color.chart)
                }
            }
            .scrollContentBackground(.hidden)
            .background(appState.trioBackgroundColor(for: colorScheme))
            .navigationTitle("Snooze Alerts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { isPresented = false }
                }
            }
            .onAppear {
                snoozeUntilDate = UserDefaults.standard
                    .object(forKey: "UserNotificationsManager.snoozeUntilDate") as? Date ?? .distantPast
                quietUntilDate = HiroQuietMode.shared.untilDate()
            }
            .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroQuietMode.changedNotification)) { _ in
                quietUntilDate = HiroQuietMode.shared.untilDate()
            }
        }
    }

    private var endSnoozeAction: some View {
        Button(role: .destructive) {
            endSnooze()
        } label: {
            Label("End Snooze", systemImage: "alarm.waves.left.and.right.fill")
        }
        .tint(.red)
    }

    private func applySnooze(_ duration: TimeInterval) {
        let trioAlertManager = resolver.resolve(TrioAlertManager.self)
        Task { @MainActor in
            await trioAlertManager?.applySnooze(for: duration)
            snoozeUntilDate = Date().addingTimeInterval(duration)
            isPresented = false
        }
    }

    private func endSnooze() {
        let trioAlertManager = resolver.resolve(TrioAlertManager.self)
        Task { @MainActor in
            await trioAlertManager?.applySnooze(for: 0)
            snoozeUntilDate = Date().addingTimeInterval(0)
        }
    }

    private func endQuietMode() {
        let trioAlertManager = resolver.resolve(TrioAlertManager.self)
        Task { @MainActor in
            await trioAlertManager?.applyQuietMode(for: 0)
            quietUntilDate = nil
        }
    }
}
