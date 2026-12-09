import Foundation
import PrivacyAppKit
import PrivacyKit
import SwiftUI

/// Reads the existing original-content journal, including acknowledged or recovered events.
struct HiroRecentAlertRow: View {
    @ObservedObject private var viewingLock = PrivacyLockController.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var latest: JournalAlert?
    @State private var showHistory = false
    private var revealsDetails: Bool { scenePhase == .active && !viewingLock.isLocked }

    var body: some View {
        Button { showHistory = true } label: {
            HStack(spacing: 7) {
                Image(systemName: "bell.fill").foregroundStyle(tint)
                if revealsDetails, let latest {
                    Text(latest.triggeredAt ?? latest.issuedAt, style: .time).monospacedDigit().foregroundStyle(.secondary)
                    Text(latest.title + " · " + latest.body).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text(revealsDetails ? String(localized: "No recent alert") : PrivacyText.attention).frame(maxWidth: .infinity, alignment: .leading)
                }
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
            }
            .font(.caption).foregroundStyle(.primary).padding(.horizontal, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).disabled(!revealsDetails)
        .padding(.horizontal, 16)
        .onAppear { reload() }
        .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroAlertJournal.changed)) { _ in reload() }
        .onChange(of: scenePhase) { _, _ in reload() }
        .onChange(of: viewingLock.isLocked) { _, _ in reload() }
        .sheet(isPresented: $showHistory) { NavigationStack { HiroAlertJournalView() } }
    }
    private var tint: Color {
        guard revealsDetails, let latest else { return .secondary }
        return PrivacyGlucoseAlarm(identifier: latest.kind)?.color.swiftUIColor ?? .secondary
    }
    static func latestObserved(_ rows: [JournalAlert], isActive: Bool, isLocked: Bool) -> JournalAlert? {
        guard isActive, !isLocked else { return nil }
        return rows.filter { $0.triggeredAt != nil }.max { $0.triggeredAt! < $1.triggeredAt! }
    }
    private func reload() {
        latest = Self.latestObserved(revealsDetails ? HiroAlertJournal.shared.recent() : [],
            isActive: scenePhase == .active, isLocked: viewingLock.isLocked)
    }
}
