import Foundation
import HiroCore
import PrivacyAppKit
import PrivacyKit
import SwiftUI

struct HiroAlertJournalView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState
    @ObservedObject private var viewingLock = PrivacyLockController.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var rows: [JournalAlert] = []
    @State private var unavailable = false
    @State private var showUnverified = false
    @ObservedObject private var destination = HiroAlertHistoryNavigation.shared

    var body: some View {
        Group {
            if viewingLock.isLocked || scenePhase != .active {
                Color.clear
            } else {
                ScrollViewReader { proxy in
                List {
                    Section {
                        HStack {
                            Text("Time").frame(width: 58, alignment: .leading)
                            Text("Original alert content").frame(maxWidth: .infinity, alignment: .leading)
                            Text("Status")
                        }.font(.caption).foregroundStyle(.secondary)
                        ForEach(rows.filter { $0.triggeredAt != nil }) { row in journalRow(row) }
                        if unavailable { Text("History is temporarily unavailable. Try again after unlocking the device.").foregroundStyle(.secondary) }
                        else if !rows.contains(where: { $0.triggeredAt != nil }) { Text("No observed alerts").foregroundStyle(.secondary) }
                    } footer: {
                        Text("Only observed triggers or delivered notifications appear above. Delivery does not confirm that a sound was heard. Records are kept for 24 hours.")
                    }
                    Section("Upcoming plans") {
                        ForEach(rows.filter(isUpcoming)) { row in journalRow(row) }
                        if !rows.contains(where: isUpcoming) { Text("No upcoming plans").foregroundStyle(.secondary) }
                    }
                    Section {
                        DisclosureGroup("Cancelled or unverified records", isExpanded: $showUnverified) {
                            ForEach(rows.filter { $0.triggeredAt == nil && !isUpcoming($0) }) { row in journalRow(row) }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(appState.trioBackgroundColor(for: colorScheme))
                .onAppear { scrollToFocus(proxy) }
                .onChange(of: rows) { _, _ in scrollToFocus(proxy) }
                .onChange(of: destination.focusedOccurrence) { _, _ in scrollToFocus(proxy) }
                }
            }
        }
        .navigationTitle("Alert History")
        .toolbar {
            if !viewingLock.isLocked && scenePhase == .active {
                Menu {
                    Button("Cancel meal reminder") { TrioApp.resolver.resolve(MealTimeReminderService.self)?.cancelPendingReminders() }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .onAppear { reload() }
        .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroAlertJournal.changed)) { _ in reload() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { reload() } else { rows = [] } }
        .onChange(of: viewingLock.isLocked) { _, _ in reload() }
    }

    private func scrollToFocus(_ proxy: ScrollViewProxy) {
        guard !viewingLock.isLocked, scenePhase == .active, let id = destination.focusedOccurrence,
              rows.contains(where: { $0.id == id }) else { return }
        if rows.contains(where: { $0.id == id && $0.triggeredAt == nil && !isUpcoming($0) }) { showUnverified = true }
        DispatchQueue.main.async { proxy.scrollTo(id, anchor: .center) }
    }
    private func reload() {
        rows = viewingLock.isLocked || scenePhase != .active ? [] : HiroAlertJournal.shared.recent()
        unavailable = HiroAlertJournal.shared.unavailable
    }

    private func status(_ row: JournalAlert) -> LocalizedStringKey {
        if row.triggeredAt != nil && row.resolvedAt != nil { return "Ended" }
        if row.acknowledgedAt != nil { return "Acknowledged" }
        if row.cancelledAt != nil { return "Cancelled" }
        if row.triggeredAt != nil { return "Observed trigger" }
        if isUpcoming(row) { return "Scheduled" }
        return "Unverified"
    }
    private func isUpcoming(_ row: JournalAlert) -> Bool {
        row.triggeredAt == nil && row.resolvedAt == nil && row.acknowledgedAt == nil &&
            row.scheduledFor.map { $0 > Date() } == true
    }
    private func journalRow(_ row: JournalAlert) -> some View {
        NavigationLink { HiroAlertJournalDetail(row: row) } label: {
            HStack(alignment: .top) {
                Text(row.triggeredAt ?? row.scheduledFor ?? row.issuedAt, format: .dateTime.hour().minute())
                    .font(.caption.monospacedDigit()).frame(width: 58, alignment: .leading)
                VStack(alignment: .leading, spacing: 4) {
                    Text(row.title).font(.subheadline)
                    if !row.body.isEmpty {
                        Text(row.body).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Text(status(row)).font(.caption).foregroundStyle(.secondary)
            }
        }
        .id(row.id)
        .listRowBackground(row.id == destination.focusedOccurrence ? Color.accentColor.opacity(0.12) : Color.clear)
    }
}

private struct HiroAlertJournalDetail: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState
    @State private var showTechnicalDetails = false
    let row: JournalAlert
    @ObservedObject private var viewingLock = PrivacyLockController.shared
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        Group {
            if !viewingLock.isLocked && scenePhase == .active {
                Form {
                    Section("Original alert content") { Text(row.title); Text(row.body) }
                    Section("Time") {
                        LabeledContent("Issued at", value: row.issuedAt.formatted())
                        if let date = row.scheduledFor { LabeledContent("Scheduled for", value: date.formatted()) }
                        if let date = row.systemScheduledAt { LabeledContent("Scheduled by iOS at", value: date.formatted()) }
                        if let date = row.triggeredAt { LabeledContent("Observed at", value: date.formatted()) }
                        if let date = row.deliveredAt { LabeledContent("Delivered at", value: date.formatted()) }
                        if let date = row.acknowledgedAt { LabeledContent("Acknowledged at", value: date.formatted()) }
                        if let date = row.cancelledAt { LabeledContent("Cancelled at", value: date.formatted()) }
                        else if let date = row.resolvedAt { LabeledContent("Ended at", value: date.formatted()) }
                    }
                    Section {
                        DisclosureGroup("Technical details", isExpanded: $showTechnicalDetails) {
                            LabeledContent("Source", value: row.source)
                            LabeledContent("Identifier", value: row.kind)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(appState.trioBackgroundColor(for: colorScheme))
            } else { Color.clear }
        }.navigationTitle("Alert Details")
    }
}
