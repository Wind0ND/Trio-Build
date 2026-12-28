import Combine
import Foundation
import LoopKit
import SwiftUI
import UIKit
import PrivacyKit
import PrivacyAppKit

protocol TrioModalAlertResponder: AnyObject {
    func handleAcknowledgement(identifier: LoopKit.Alert.Identifier)
    /// Dismissal applies only to the matching type or device tier. Current lows share a pause.
    func requestSnooze(identifier: LoopKit.Alert.Identifier, duration: TimeInterval)
    /// Returns true if the alert is still tracked by the manager. Used by
    /// `.delayed` timers to skip stale fires after the app resumes from
    /// suspension — the timer fires immediately on resume, and without this
    /// gate a banner would appear for an already-retracted alert.
    /// A `.delayed`/`.repeating` alert's timer just fired and the alert is
    /// genuinely live (not stale, not snoozed). The manager starts the
    /// audible channel here — at arm time it would fire 20 minutes early.
    func alertDidFire(_ alert: LoopKit.Alert)
    func isAlertActive(identifier: LoopKit.Alert.Identifier) -> Bool
    /// True if a global snooze is active. Non-critical `.delayed`/`.repeating`
    /// banners check this at fire time so a previously-scheduled banner
    /// (e.g. Not-Looping at +20m) stays silent during the snooze window.
    func isSnoozeActive(at date: Date) -> Bool
    func stopActiveRingingAudio()
}

extension TrioModalAlertResponder {
    func stopActiveRingingAudio() {}
}

final class TrioModalAlertScheduler: ObservableObject {
    weak var responder: TrioModalAlertResponder?

    @Published private(set) var active: [LoopKit.Alert] = []
    @Published private(set) var activeRingingTitle: String?
    private var pending: [LoopKit.Alert.Identifier: Timer] = [:]

    func schedule(_ alert: LoopKit.Alert) {
        DispatchQueue.main.async { [weak self] in self?.scheduleOnMain(alert) }
    }

    func unschedule(identifier: LoopKit.Alert.Identifier) {
        DispatchQueue.main.async { [weak self] in self?.unscheduleOnMain(identifier: identifier) }
    }

    func acknowledge(identifier: LoopKit.Alert.Identifier) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.acknowledge(identifier: identifier) }
            return
        }
        responder?.handleAcknowledgement(identifier: identifier)
        remove(identifier: identifier)
    }

    /// Drops every active banner that doesn't pierce snooze. Called from `applySnooze` so
    /// banners visible at the moment a global snooze starts disappear too — otherwise they'd
    /// outlive the alarm they advertised.
    func clearNonCriticalBanners() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.clearNonCriticalBanners() }
            return
        }
        active.removeAll { !$0.piercesSnooze }
    }

    func clearAllBanners() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.clearAllBanners() }
            return
        }
        active.removeAll()
        activeRingingTitle = nil
    }

    func setActiveRingingTitle(_ title: String?) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.setActiveRingingTitle(title) }
            return
        }
        activeRingingTitle = title
    }

    func stopActiveRingingAudio() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.stopActiveRingingAudio() }
            return
        }
        activeRingingTitle = nil
        responder?.stopActiveRingingAudio()
    }

    func snooze(identifier: LoopKit.Alert.Identifier, duration: TimeInterval) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.snooze(identifier: identifier, duration: duration)
            }
            return
        }
        responder?.requestSnooze(identifier: identifier, duration: duration)
        // Drop the in-app banner too — the global snooze mutes the queue,
        // and leaving this specific banner hanging would be noise.
        remove(identifier: identifier)
    }

    /// "Snooze all" entry point from the expanded stack header. Each alert
    /// goes through its own routing — glucose per-type, device per-category,
    /// everything else global — so a mixed stack snoozes correctly bucket by
    /// bucket.
    func snoozeAll(duration: TimeInterval) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.snoozeAll(duration: duration) }
            return
        }
        let identifiers = active.map(\.identifier)
        for identifier in identifiers {
            let configured = HiroAlarmControls.isGlucose(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
                ? HiroAlarmControls.glucoseRepeatInterval : duration
            responder?.requestSnooze(identifier: identifier, duration: configured)
        }
        active.removeAll()
    }

    private func scheduleOnMain(_ alert: LoopKit.Alert) {
        guard alert.foregroundContent != nil else { return }
        switch alert.trigger {
        case .immediate:
            insert(alert)
        case let .delayed(interval):
            scheduleTimer(alert: alert, interval: interval, repeats: false)
        case let .repeating(interval):
            scheduleTimer(alert: alert, interval: interval, repeats: true)
        }
    }

    private func unscheduleOnMain(identifier: LoopKit.Alert.Identifier) {
        pending.removeValue(forKey: identifier)?.invalidate()
        remove(identifier: identifier)
    }

    /// Outcome of a `.delayed`/`.repeating` timer fire, factored out of the
    /// timer closure so the snooze-pierce gate is unit-testable as a pure
    /// function. See `shouldInsertOnFire`.
    enum FireDecision: Equatable {
        case insert
        case suppressKeepPending
        case dropStale
    }

    /// Pure decision for what a timer fire should do, given the alert's
    /// snooze-piercing status and the manager's current active/snooze state.
    /// - `dropStale`: alert no longer tracked — skip and drop pending.
    /// - `suppressKeepPending`: non-piercing banner muted by global snooze.
    /// - `insert`: present the banner.
    static func shouldInsertOnFire(
        piercesSnooze: Bool,
        isAlertActive: Bool,
        isSnoozeActive: Bool
    ) -> FireDecision {
        guard isAlertActive else { return .dropStale }
        if !piercesSnooze, isSnoozeActive { return .suppressKeepPending }
        return .insert
    }

    private func scheduleTimer(alert: LoopKit.Alert, interval: TimeInterval, repeats: Bool) {
        if pending[alert.identifier] != nil { return }
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: repeats) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self else { return }
                // Skip stale fires (e.g. iOS suspended the app for longer
                // than `interval`; on resume the timer fires immediately
                // even if the underlying alert was already retracted).
                let isAlertActive = self.responder?.isAlertActive(identifier: alert.identifier) ?? true
                // Honor active global snooze, except for alerts that pierce it.
                let isSnoozeActive = self.responder?.isSnoozeActive(at: Date()) == true
                switch Self.shouldInsertOnFire(
                    piercesSnooze: alert.piercesSnooze,
                    isAlertActive: isAlertActive,
                    isSnoozeActive: isSnoozeActive
                ) {
                case .dropStale:
                    self.pending.removeValue(forKey: alert.identifier)
                case .suppressKeepPending:
                    if !repeats {
                        self.pending.removeValue(forKey: alert.identifier)
                    }
                case .insert:
                    self.insert(alert)
                    self.responder?.alertDidFire(alert)
                    if !repeats {
                        self.pending.removeValue(forKey: alert.identifier)
                    }
                }
            }
        }
        pending[alert.identifier] = timer
    }

    private func insert(_ alert: LoopKit.Alert) {
        guard !active.contains(where: { $0.identifier == alert.identifier }) else { return }
        active.append(alert)
        sortByPriority()
    }

    private func remove(identifier: LoopKit.Alert.Identifier) {
        active.removeAll { $0.identifier == identifier }
    }

    private func sortByPriority() {
        active.sort { Self.rank(of: $0.interruptionLevel) < Self.rank(of: $1.interruptionLevel) }
    }

    /// Lower rank = higher severity. Matches `DeviceAlertsStore.severityRank`
    /// so the sort convention is consistent across the alert pipeline.
    private static func rank(of level: LoopKit.Alert.InterruptionLevel) -> Int {
        switch level {
        case .critical: return 0
        case .timeSensitive: return 1
        case .active: return 2
        }
    }
}

struct TrioAlertBanner: View {
    let alert: LoopKit.Alert
    let onSnooze: (TimeInterval) -> Void

    @AppStorage(PrivacyPreference.alertsKey) private var privateAlerts = false
    @ObservedObject private var viewingLock = PrivacyLockController.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var presentedAt = Date()
    @State private var dragOffset: CGSize = .zero

    private var content: LoopKit.Alert.Content? {
        _ = privateAlerts
        return TrioPrivacyAlert.inAppContent(alert.foregroundContent, for: alert,
            isActive: scenePhase == .active && UIApplication.shared.applicationState == .active,
            isLocked: viewingLock.isLocked, enabled: privateAlerts)
    }

    private var symbolName: String {
        switch alert.interruptionLevel {
        case .critical: return "exclamationmark.octagon.fill"
        case .timeSensitive: return "exclamationmark.triangle.fill"
        case .active: return "info.circle.fill"
        }
    }

    private var accent: Color {
        if privateAlerts, let kind = TrioPrivacyAlert.kind(alert) { return kind.color.swiftUIColor }
        switch alert.interruptionLevel {
        case .critical: return .red
        case .timeSensitive: return .orange
        case .active: return .blue
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbolName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(accent, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    if let title = content?.title, !title.isEmpty {
                        Text(title)
                            .font(.subheadline.weight(.semibold))
                    }
                    Spacer(minLength: 8)
                    TimelineView(.periodic(from: Date(), by: 5)) { context in
                        Text(relativeTimestamp(now: context.date))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                if let body = content?.body, !body.isEmpty {
                    Text(body)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }


        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .offset(y: min(0, dragOffset.height))
        .opacity(1 - min(abs(dragOffset.height) / CGFloat(200), 0.4))
        .gesture(
            // Swipe-up — iOS-banner gesture; tracks the drag visually then
            // commits a 15-minute snooze past −50pt. Springs back otherwise.
            DragGesture(minimumDistance: 8)
                .onChanged { value in
                    guard value.translation.height < 0 else { return }
                    dragOffset = value.translation
                }
                .onEnded { value in
                    if value.translation.height < -50 {
                        onSnooze(BaseTrioAlertManager.quickSnooze)
                    } else {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            dragOffset = .zero
                        }
                    }
                }
        )
        .onTapGesture {
            let occurrence = (alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String).flatMap(UUID.init(uuidString:))
            Task { await HiroAlertBannerAction.open(occurrence: occurrence, presentedIdentifier: alert.identifier) }
        }
        .contextMenu {
            Button { onSnooze(BaseTrioAlertManager.quickSnooze) } label: { Label(String(localized: "Stop"), systemImage: "stop.circle") }
        }
    }

    private func relativeTimestamp(now: Date) -> String {
        let elapsed = now.timeIntervalSince(presentedAt)
        if elapsed < 5 {
            return String(localized: "now")
        } else if elapsed < 60 {
            return String(format: String(localized: "%ds ago"), Int(elapsed))
        } else if elapsed < 3600 {
            return String(format: String(localized: "%dm ago"), Int(elapsed / 60))
        } else {
            return String(format: String(localized: "%dh ago"), Int(elapsed / 3600))
        }
    }
}

struct TrioAlertModifier: ViewModifier {
    @ObservedObject var scheduler: TrioModalAlertScheduler
    @State private var isExpanded = false
    @AppStorage(HiroAlarmControls.bannersKey) private var showBanners = false
    @AppStorage(PrivacyPreference.alertsKey) private var privateAlerts = false

    private static let maxStackedVisible = 3

    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            VStack(spacing: 8) {
                if let ringingTitle = scheduler.activeRingingTitle {
                    Button {
                        scheduler.stopActiveRingingAudio()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "speaker.wave.3.fill")
                                .font(.subheadline.weight(.semibold))
                            Text(
                                privateAlerts || ringingTitle.isEmpty
                                    ? String(localized: "Alarm ringing · Tap to stop")
                                    : String(format: String(localized: "%@ · Tap to stop"), ringingTitle)
                            )
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            Spacer(minLength: 4)
                            Image(systemName: "stop.circle.fill")
                                .font(.title3)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.red.gradient, in: Capsule())
                        .shadow(color: .black.opacity(0.24), radius: 10, y: 4)
                    }
                    .buttonStyle(.plain)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                if showBanners && !scheduler.active.isEmpty {
                    bannerStack
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .zIndex(1000)
        }
        .onChange(of: scheduler.active.count) { _, newCount in
            if newCount <= 1 { isExpanded = false }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: scheduler.active.map(\.identifier.value))
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: scheduler.activeRingingTitle)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: isExpanded)
    }

    @ViewBuilder private var bannerStack: some View {
        if isExpanded || scheduler.active.count <= 1 {
            VStack(spacing: 8) {
                if scheduler.active.count > 1 {
                    snoozeAllHeader
                }
                ForEach(scheduler.active, id: \.identifier) { alert in
                    TrioAlertBanner(
                        alert: alert,
                        onSnooze: { duration in
                            scheduler.snooze(identifier: alert.identifier, duration: duration)
                        }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        } else {
            collapsedStack
        }
    }

    /// iOS-style "clear all" affordance at the top of the expanded stack.
    /// Runs every active alert through its own snooze routing — glucose
    /// per-type, device per-category, etc.
    private var snoozeAllHeader: some View {
        HStack {
            Spacer()
            Button {
                scheduler.snoozeAll(duration: BaseTrioAlertManager.quickSnooze)
            } label: {
                HStack(spacing: 4) {
                    Text(String(localized: "Stop all alarms"))
                        .font(.footnote.weight(.semibold))
                    Image(systemName: "moon.zzz.fill")
                        .font(.footnote)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var collapsedStack: some View {
        let visible = scheduler.active.prefix(Self.maxStackedVisible)
        return VStack(spacing: 8) {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { isExpanded = true }
            } label: {
                Label("Show all alerts", systemImage: "rectangle.stack")
            }
            .buttonStyle(.bordered)
            ZStack(alignment: .top) {
                ForEach(Array(visible.enumerated().reversed()), id: \.element.identifier) { index, alert in
                    TrioAlertBanner(
                        alert: alert,
                        onSnooze: { duration in
                            scheduler.snooze(identifier: alert.identifier, duration: duration)
                        }
                    )
                    .scaleEffect(1 - CGFloat(index) * 0.04, anchor: .top)
                    .offset(y: CGFloat(index) * 14)
                    .opacity(1 - Double(index) * 0.25)
                    .allowsHitTesting(index == 0)
                    .zIndex(Double(Self.maxStackedVisible - index))
                }
            }
        }
    }
}

extension View {
    func trioAlerts(_ scheduler: TrioModalAlertScheduler) -> some View {
        modifier(TrioAlertModifier(scheduler: scheduler))
    }
}

#if DEBUG
    extension TrioModalAlertScheduler {
        /// Test-only seam: seeds the published `active` queue so tests can exercise
        /// `clearNonCriticalBanners()` without driving the private `insert` path.
        func seedForTesting(_ alerts: [LoopKit.Alert]) { active = alerts }
    }
#endif
