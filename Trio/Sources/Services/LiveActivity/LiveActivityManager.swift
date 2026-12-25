import ActivityKit
import Combine
import CoreData
import Foundation
import Swinject
import UIKit
import PrivacyKit
import OttaiKit

/// A disabled session invalidates even snapshots that resume after the user turns activities back on.
@MainActor final class LiveActivityLifecycle {
    typealias Authorization = @MainActor () -> Bool
    private var generation: UInt64 = 0
    private var cleanup: Task<Void, Never>?

    func prepare(
        userEnabled: @escaping Authorization,
        systemEnabled: @escaping Authorization,
        endAll: @escaping @MainActor () async -> Void
    ) async -> Authorization? {
        guard userEnabled(), systemEnabled() else {
            generation &+= 1
            if cleanup == nil {
                cleanup = Task { @MainActor in
                    await endAll()
                    self.cleanup = nil
                }
            }
            await cleanup?.value
            return nil
        }

        let session = generation
        // Do not adopt a system activity while an earlier shutdown is still ending it.
        await cleanup?.value
        let authorized: Authorization = { self.generation == session && userEnabled() && systemEnabled() }
        return authorized() ? authorized : nil
    }

    static func targets<Handle>(current: Handle?, existing: [Handle], id: (Handle) -> String) -> [Handle] {
        var seen = Set<String>()
        return ((current.map { [$0] } ?? []) + existing).filter { seen.insert(id($0)).inserted }
    }

    nonisolated static let proactiveRecreationAge: TimeInterval = 6.5 * 3600

    nonisolated static func needsProactiveRecreation(
        startedAt: Date,
        now: Date = Date(),
        maxAge: TimeInterval = proactiveRecreationAge
    ) -> Bool {
        now.timeIntervalSince(startedAt) > maxAge
    }

    nonisolated static func shouldAttemptCreationAfterCooldown(
        allowBackgroundRequest: Bool,
        startedRecreationInForeground: Bool,
        isAppActive: Bool
    ) -> Bool {
        allowBackgroundRequest || startedRecreationInForeground || isAppActive
    }

    nonisolated static let alarmKitReattachWindow: TimeInterval = 30 * 60
    nonisolated static let alarmKitReattachMinActivityAge: TimeInterval = 10
    nonisolated static let rapidRevisitMinInterval: TimeInterval = 2.5
    nonisolated static let rapidRevisitMaxInterval: TimeInterval = 20.0
    nonisolated static let rapidRevisitMinActivityAge: TimeInterval = 15.0

    nonisolated static func needsReattachAfterAlarmKit(
        alarmEndedAt: Date?,
        activityStartedAt: Date?,
        now: Date = Date(),
        maxWindow: TimeInterval = alarmKitReattachWindow,
        minActivityAge: TimeInterval = alarmKitReattachMinActivityAge
    ) -> Bool {
        guard let alarmEndedAt, let activityStartedAt else { return false }
        let elapsedSinceAlarm = now.timeIntervalSince(alarmEndedAt)
        guard elapsedSinceAlarm >= 0, elapsedSinceAlarm <= maxWindow else { return false }
        guard now.timeIntervalSince(activityStartedAt) >= minActivityAge else { return false }
        return activityStartedAt <= alarmEndedAt
    }

    nonisolated static func shouldForceRecreateOnRapidForegroundRevisit(
        previousActivationAt: Date?,
        currentActivationAt: Date,
        activityStartedAt: Date?,
        lastForcedRecreationAt: Date?
    ) -> Bool {
        guard let previousActivationAt else { return false }
        let revisitGap = currentActivationAt.timeIntervalSince(previousActivationAt)
        guard revisitGap >= rapidRevisitMinInterval, revisitGap <= rapidRevisitMaxInterval else {
            return false
        }
        if let activityStartedAt,
           currentActivationAt.timeIntervalSince(activityStartedAt) < rapidRevisitMinActivityAge
        {
            return false
        }
        if let lastForcedRecreationAt,
           currentActivationAt.timeIntervalSince(lastForcedRecreationAt) < rapidRevisitMaxInterval
        {
            return false
        }
        return true
    }

    static func cooldownRemaining(since endedAt: Date?, now: Date = Date(), cooldown: TimeInterval = 2.0) -> TimeInterval {
        guard let endedAt else { return 0 }
        return max(0, cooldown - now.timeIntervalSince(endedAt))
    }
}

@available(iOS 16.2, *) private struct ActiveActivity {
    let activity: Activity<LiveActivityAttributes>

    /// Determines if the current activity needs to be recreated.
    ///
    /// Stale activities are refreshed in place; proactive recreation refreshes after 6.5 hours on foreground visits.
    func needsRecreation(updatingPrivateContent _: Bool) -> Bool {
        switch activity.activityState {
        case .dismissed,
             .ended:
            return true
        case .stale,
             .active:
            break
        @unknown default:
            return true
        }
        return LiveActivityLifecycle.needsProactiveRecreation(startedAt: activity.attributes.startDate)
    }
}

final class LiveActivityData: ObservableObject {
    /// Determination data used to update live activity state.
    @Published var determination: DeterminationData?
    /// The most recent IoB data
    @Published var iob: Decimal?
    /// Array of glucose readings fetched from persistent storage.
    @Published var glucoseFromPersistence: [GlucoseData]?
    /// The current override data (if any).
    @Published var override: OverrideData?
    /// The current temp target data (if any).
    @Published var tempTarget: TempTargetData?
    /// The widget items displayed within the live activity.
    @Published var widgetItems: [LiveActivityAttributes.LiveActivityItem]?
}

/// A service managing live activity updates and state management.
///
/// This class handles the creation, update, and termination of live activities based on various data sources
/// (e.g. Core Data notifications, glucose updates, settings changes). It integrates with system notifications,
/// dependency injection, and user defaults to ensure that the live activity reflects the current app state.
///
/// Additionally, it supports a restart functionality (via `restartActivityFromLiveActivityIntent()`)
/// via iOS shortcuts, similar to other iOS apps like xDrip4iOS or Sweet Dreams.
@available(iOS 16.2, *) final class LiveActivityManager: Injectable, ObservableObject, SettingsObserver {
    @Injected() private var settingsManager: SettingsManager!
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var storage: FileStorage!
    @Injected() var glucoseStorage: GlucoseStorage!
    @Injected() private var iobService: IOBService!

    private let activityAuthorizationInfo = ActivityAuthorizationInfo()
    /// Indicates whether system live activities are enabled.
    @Published private(set) var systemEnabled: Bool

    /// Returns the current Trio settings.
    private var settings: TrioSettings {
        settingsManager.settings
    }

    /// The current active live activity.
    static let alarmKitSessionEndedNotification = Notification.Name("hiro.alarmKit.sessionEnded")
    private static let springBoardTeardownCooldown: TimeInterval = 2.0
    private static let proactiveForegroundGrace: Duration = .milliseconds(2500)
    private static let alarmKitSettleGrace: Duration = .milliseconds(500)
    private var currentActivity: ActiveActivity?
    private var lastActivityEndedAt: Date?
    private var lastAlarmKitEndedAt: Date?
    private var lastForegroundActivationAt: Date?
    private var lastForcedRecreationAt: Date?
    @MainActor private lazy var lifecycle = LiveActivityLifecycle()
    private var pushTask: Task<Void, Never>?
    private var hasPendingPush = false
    private var pendingImmediate = false
    private var pendingForceRefresh = false
    private var pendingForceRecreate = false
    private var stateObserverTask: Task<Void, Never>?
    private var lastPublished: (activityID: String, state: LiveActivityAttributes.ContentState, staleDate: Date?)?

    private var data = LiveActivityData()
    private var recoveredGridReceipt: (measuredAt: Date, receivedAt: Date)?
    private var lastPublicationEvent = Date.distantPast
    private var coverSessionSeed: Int = {
        let stored = UserDefaults.standard.integer(forKey: PrivacyPreference.coverSeedKey)
        return stored != 0 ? stored : Int(Date().timeIntervalSince1970)
    }()

    /// A dispatch queue for handling Core Data change notifications.
    private let queue = DispatchQueue(label: "LiveActivityBridge.queue", qos: .userInitiated)
    private var coreDataPublisher: AnyPublisher<Set<NSManagedObjectID>, Never>?
    private var subscriptions = Set<AnyCancellable>()

    /// Initializes a new instance of `LiveActivityBridge` and sets up observers, subscribers, and notifications.
    ///
    /// - Parameter resolver: The dependency injection resolver.
    init(resolver: Resolver) {
        coreDataPublisher =
            CoreDataStack.shared.entityChangePublisher
                .receive(on: queue)
                .share()
                .eraseToAnyPublisher()

        systemEnabled = activityAuthorizationInfo.areActivitiesEnabled
        injectServices(resolver)
        setupNotifications()
        registerHandler()
        monitorForLiveActivityAuthorizationChanges()
        broadcaster.register(SettingsObserver.self, observer: self)
        loadInitialData()
    }

    deinit {
        pushTask?.cancel()
        stateObserverTask?.cancel()
    }

    /// Sets up application notifications that trigger live activity updates when the app state changes.
    private func setupNotifications() {
        let notificationCenter = Foundation.NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(privacyChanged), name: PrivacyPreference.changed, object: nil)
        notificationCenter.addObserver(
            forName: OttaiGridRecoveryReceipt.notification, object: nil, queue: .main
        ) { [weak self] notification in
            guard let measuredAt = notification.userInfo?[OttaiGridRecoveryReceipt.measuredAtKey] as? Date,
                  let receivedAt = notification.userInfo?[OttaiGridRecoveryReceipt.receivedAtKey] as? Date
            else { return }
            Task { @MainActor in
                guard let self else { return }
                // Match this receipt to its actual saved sample before granting display freshness.
                self.recoveredGridReceipt = (measuredAt, receivedAt)
                self.schedulePush(immediate: true)
            }
        }
        notificationCenter
            .addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil) { [weak self] _ in
                Task { @MainActor in
                    self?.schedulePush(immediate: true)
                }
            }
        notificationCenter
            .addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil) { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    let now = Date()
                    let forceRecreate = LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
                        previousActivationAt: self.lastForegroundActivationAt,
                        currentActivationAt: now,
                        activityStartedAt: self.currentActivity?.activity.attributes.startDate,
                        lastForcedRecreationAt: self.lastForcedRecreationAt
                    )
                    self.lastForegroundActivationAt = now
                    if forceRecreate {
                        info(.liveActivity, "Rapid foreground revisit detected; scheduling Live Activity recreation")
                    }
                    self.schedulePush(immediate: true, forceRefresh: true, forceRecreate: forceRecreate)
                }
            }
        notificationCenter
            .addObserver(forName: Self.alarmKitSessionEndedNotification, object: nil, queue: nil) { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    self.lastAlarmKitEndedAt = Date()
                    self.schedulePush(immediate: false, forceRefresh: true)
                }
            }
        notificationCenter.addObserver(
            self,
            selector: #selector(loadWidgetItems),
            name: .liveActivityOrderDidChange,
            object: nil
        )
    }

    @objc private func privacyChanged() {
        Task { @MainActor in
            let storedSeed = UserDefaults.standard.integer(forKey: PrivacyPreference.coverSeedKey)
            if storedSeed != 0 && storedSeed != self.coverSessionSeed {
                self.coverSessionSeed = storedSeed
            }
            self.schedulePush(immediate: true)
        }
    }

    /// Called when the app settings change.
    ///
    /// This method triggers an update to the live activity content state based on the new settings.
    /// - Parameter _: The updated `TrioSettings`.
    func settingsDidChange(_: TrioSettings) {
        Task { @MainActor in
            self.schedulePush(immediate: true)
        }
    }

    /// Coalesces bursts into one serialized `@MainActor` publication pass.
    @MainActor private func schedulePush(
        immediate: Bool,
        forceRefresh: Bool = false,
        forceRecreate: Bool = false
    ) {
        hasPendingPush = true
        if immediate { pendingImmediate = true }
        if forceRefresh { pendingForceRefresh = true }
        if forceRecreate { pendingForceRecreate = true }
        guard pushTask == nil else { return }
        pushTask = Task { @MainActor [weak self] in
            await self?.drainPushQueue()
        }
    }

    @MainActor private func drainPushQueue() async {
        defer {
            pushTask = nil
            if hasPendingPush && !Task.isCancelled {
                schedulePush(
                    immediate: pendingImmediate,
                    forceRefresh: pendingForceRefresh,
                    forceRecreate: pendingForceRecreate
                )
            }
        }
        while hasPendingPush && !Task.isCancelled {
            let immediate = pendingImmediate
            let forceRefresh = pendingForceRefresh
            let forceRecreate = pendingForceRecreate
            hasPendingPush = false
            pendingImmediate = false
            pendingForceRefresh = false
            pendingForceRecreate = false
            if !immediate {
                try? await Task.sleep(for: .milliseconds(400))
                guard !Task.isCancelled else { return }
                // Absorb updates arriving during debounce.
                if hasPendingPush {
                    let nextForce = forceRefresh || pendingForceRefresh
                    let nextRecreate = forceRecreate || pendingForceRecreate
                    hasPendingPush = false
                    pendingImmediate = false
                    pendingForceRefresh = false
                    pendingForceRecreate = false
                    await pushCurrentContent(forceRefresh: nextForce, forceRecreate: nextRecreate)
                    continue
                }
            }
            await pushCurrentContent(forceRefresh: forceRefresh, forceRecreate: forceRecreate)
        }
    }

    /// Registers handlers for Core Data changes related to overrides, glucose readings, and determinations.
    private func registerHandler() {
        coreDataPublisher?.filteredByEntityName("OverrideStored").sink { [weak self] _ in
            Task { @MainActor in await self?.loadOverrides() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("TempTargetStored").sink { [weak self] _ in
            Task { @MainActor in await self?.loadTempTarget() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("GlucoseStored").sink { [weak self] _ in
            Task { @MainActor in await self?.loadGlucose() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("OrefDetermination")
            .debounce(for: .seconds(2), scheduler: DispatchQueue.global(qos: .utility))
            .sink { [weak self] _ in
                Task { @MainActor in await self?.loadDetermination() }
            }.store(in: &subscriptions)

        iobService.iobPublisher
            .debounce(for: .seconds(2), scheduler: DispatchQueue.global(qos: .utility))
            .sink { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    let newIOB = self.iobService.currentIOB
                    guard self.data.iob != newIOB else { return }
                    self.data.iob = newIOB
                    self.schedulePush(immediate: false)
                }
            }.store(in: &subscriptions)
    }

    /// Fetches and maps new determination data and updates the live activity content state.
    @MainActor private func loadDetermination(schedule: Bool = true) async {
        do {
            data.determination = try await fetchAndMapDetermination()
            if schedule { schedulePush(immediate: false) }
        } catch {
            warning(.liveActivity, "Fetching determination for Live Activity failed", error: error)
        }
    }

    /// Fetches and maps override data and updates the live activity content state.
    @MainActor private func loadOverrides(schedule: Bool = true) async {
        do {
            data.override = try await fetchAndMapOverride()
            if schedule { schedulePush(immediate: false) }
        } catch {
            warning(.liveActivity, "Fetching override for Live Activity failed", error: error)
        }
    }

    /// Fetches and maps temp target data and updates the live activity content state.
    @MainActor private func loadTempTarget(schedule: Bool = true) async {
        do {
            data.tempTarget = try await fetchAndMapTempTarget()
            if schedule { schedulePush(immediate: false) }
        } catch {
            warning(.liveActivity, "Fetching temp target for Live Activity failed", error: error)
        }
    }

    /// Handles changes to the live activity order.
    ///
    /// Loads widget items from user defaults and triggers an update to the live activity order.
    @objc private func loadWidgetItems() {
        Task { @MainActor in
            self.data.widgetItems = UserDefaults.standard.loadLiveActivityOrderFromUserDefaults() ?? LiveActivityAttributes
                .LiveActivityItem.defaultItems
            self.schedulePush(immediate: true)
        }
    }

    /// Sets up the array of glucose data from persistent storage and triggers an update to the live activity.
    @MainActor private func loadGlucose(schedule: Bool = true) async {
        do {
            data.glucoseFromPersistence = try await fetchAndMapGlucose()
            if schedule { schedulePush(immediate: false) }
        } catch {
            warning(.liveActivity, "Fetching glucose for Live Activity failed", error: error)
        }
    }

    private func loadInitialData() {
        Task { @MainActor in
            // Clean up activities left by the previous process even if the first Core Data fetch fails.
            _ = await self.prepareActivity()
            await self.loadGlucose(schedule: false)
            await self.loadOverrides(schedule: false)
            await self.loadTempTarget(schedule: false)
            await self.loadDetermination(schedule: false)
            self.data.widgetItems = UserDefaults.standard.loadLiveActivityOrderFromUserDefaults() ?? LiveActivityAttributes
                .LiveActivityItem.defaultItems
            self.schedulePush(immediate: true)
        }
    }

    /// Reconcile immediately on revocation, even if there are no more CGM updates.
    private func monitorForLiveActivityAuthorizationChanges() {
        Task { @MainActor [weak self, activityAuthorizationInfo] in
            for await activityState in activityAuthorizationInfo.activityEnablementUpdates {
                guard let self else { return }
                guard activityState != self.systemEnabled else { continue }
                self.systemEnabled = activityState
                self.schedulePush(immediate: true)
            }
        }
    }

    @MainActor private func prepareActivity() async -> LiveActivityLifecycle.Authorization? {
        await lifecycle.prepare(
            userEnabled: { self.settings.useLiveActivity },
            systemEnabled: { self.systemEnabled && self.activityAuthorizationInfo.areActivitiesEnabled },
            endAll: { await self.endActivity() }
        )
    }

    @MainActor private func observeState(of activity: Activity<LiveActivityAttributes>) {
        stateObserverTask?.cancel()
        let id = activity.id
        stateObserverTask = Task { @MainActor [weak self] in
            for await newState in activity.activityStateUpdates {
                guard !Task.isCancelled, let self else { return }
                debug(.liveActivity, "Live Activity \(id) state changed to \(newState)")
                if newState == .ended || newState == .dismissed {
                    if self.currentActivity?.activity.id == id {
                        self.currentActivity = nil
                        self.lastPublished = nil
                    }
                    self.lastActivityEndedAt = Date()
                    if UIApplication.shared.applicationState == .active {
                        self.schedulePush(immediate: true)
                    }
                    return
                }
            }
        }
    }

    /// Pushes an update to the live activity with the specified content state.
    ///
    /// If an existing activity requires recreation or is outdated, this method ends it and starts a new one.
    /// Otherwise, it updates the current live activity.
    @MainActor private func pushUpdate(
        _ rawState: LiveActivityAttributes.ContentState,
        isAuthorized: @escaping @MainActor () -> Bool,
        allowBackgroundRequest: Bool = false,
        forceRefresh: Bool = false,
        forceRecreate: Bool = false
    ) async {
        guard isAuthorized() else { return }
        // Reject an older queued update after the user switches display mode.
        guard (rawState.privacy != nil) == PrivacyPreference.displayEnabled else { return }
        let state = rawState.fittedForActivityKit()
        if currentActivity == nil {
            // try to restore an existing activity
            currentActivity = Activity<LiveActivityAttributes>.activities
                .filter { $0.activityState != .ended && $0.activityState != .dismissed }
                .max { $0.attributes.startDate < $1.attributes.startDate }.map {
                    ActiveActivity(activity: $0)
                }

            if let currentActivity {
                debug(.liveActivity, "Restored Live Activity \(currentActivity.activity.id)")
                observeState(of: currentActivity.activity)
            }
        }

        // End all unknown activities except the current one
        for unknownActivity in Activity<LiveActivityAttributes>.activities
            .filter({ self.currentActivity?.activity.id != $0.id })
        {
            guard isAuthorized() else { return }
            await unknownActivity.end(nil, dismissalPolicy: .immediate)
        }

        guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
        let staleDate: Date? = {
            if let privacy = state.privacy {
                return privacy.staleDate > Date.now ? privacy.staleDate : nil
            }
            return min(state.glucoseMeasuredAt ?? state.date ?? Date.now, Date.now).addingTimeInterval(360)
        }()
        let content = ActivityContent(state: state, staleDate: staleDate)

        var startedRecreationInForeground = false
        var recreationBackgroundTaskID: UIBackgroundTaskIdentifier = .invalid
        defer {
            if recreationBackgroundTaskID != .invalid {
                endBackgroundTaskSafely(&recreationBackgroundTaskID, taskName: "Recreate Live Activity")
            }
        }

        if let active = currentActivity,
           UIApplication.shared.applicationState == .active
        {
            let isTerminalState = active.activity.activityState != .active && active.activity.activityState != .stale
            let needsAlarmReattach = LiveActivityLifecycle.needsReattachAfterAlarmKit(
                alarmEndedAt: lastAlarmKitEndedAt,
                activityStartedAt: active.activity.attributes.startDate
            )
            let needsProactiveAge = active.needsRecreation(updatingPrivateContent: state.privacy != nil)
            let recreationReason: String? = {
                if isTerminalState { return "terminalState" }
                if forceRecreate { return "rapidForegroundRevisit" }
                if needsAlarmReattach { return "alarmKitReattach" }
                if needsProactiveAge { return "proactiveAge" }
                return nil
            }()

            if let recreationReason {
                if recreationReason == "proactiveAge" {
                    // Avoid destroying a healthy Live Activity during a brief app glance.
                    try? await Task.sleep(for: Self.proactiveForegroundGrace)
                    guard !Task.isCancelled,
                          isAuthorized(),
                          (state.privacy != nil) == PrivacyPreference.displayEnabled,
                          UIApplication.shared.applicationState == .active,
                          currentActivity?.activity.id == active.activity.id
                    else {
                        if let stillCurrent = currentActivity,
                           stillCurrent.activity.activityState == .active
                        {
                            debug(.liveActivity, "Skipped proactive Live Activity recreation after brief foreground visit")
                            await stillCurrent.activity.update(content)
                            if isAuthorized(), currentActivity?.activity.id == stillCurrent.activity.id {
                                lastPublished = (stillCurrent.activity.id, state, staleDate)
                                recordPublication()
                            }
                        }
                        return
                    }
                } else if recreationReason == "alarmKitReattach" {
                    // Allow SpringBoard's AlarmKit presentation teardown to finish before re-mounting.
                    try? await Task.sleep(for: Self.alarmKitSettleGrace)
                    guard !Task.isCancelled,
                          isAuthorized(),
                          (state.privacy != nil) == PrivacyPreference.displayEnabled,
                          UIApplication.shared.applicationState == .active,
                          currentActivity?.activity.id == active.activity.id
                    else {
                        return
                    }
                }
                if recreationReason == "rapidForegroundRevisit" {
                    lastForcedRecreationAt = Date()
                }
                startedRecreationInForeground = true
                recreationBackgroundTaskID = startBackgroundTask(withName: "Recreate Live Activity")
                info(.liveActivity, "Recreating Live Activity \(active.activity.id) (reason: \(recreationReason))")
                await endActivity(isAuthorized: isAuthorized)
                for _ in 0 ..< 10 {
                    guard isAuthorized(), !Task.isCancelled else { return }
                    if Activity<LiveActivityAttributes>.activities.allSatisfy({ $0.activityState == .ended || $0.activityState == .dismissed }) {
                        break
                    }
                    try? await Task.sleep(for: .milliseconds(150))
                }
                guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
            }
        }

        if let stillCurrent = currentActivity {
            if !forceRefresh,
               let last = lastPublished,
               last.activityID == stillCurrent.activity.id,
               stillCurrent.activity.activityState == .active,
               last.state == state,
               last.staleDate == staleDate
            {
                return
            }
            guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
            debug(.liveActivity, "Updating Live Activity \(stillCurrent.activity.id)")
            await stillCurrent.activity.update(content)
            guard isAuthorized(), self.currentActivity?.activity.id == stillCurrent.activity.id else { return }
            lastPublished = (stillCurrent.activity.id, state, staleDate)
            recordPublication()
        } else {
            guard LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
                allowBackgroundRequest: allowBackgroundRequest,
                startedRecreationInForeground: startedRecreationInForeground,
                isAppActive: UIApplication.shared.applicationState == .active
            ) else {
                debug(.liveActivity, "Deferred Live Activity creation until app becomes active")
                return
            }
            let remaining = LiveActivityLifecycle.cooldownRemaining(
                since: lastActivityEndedAt,
                cooldown: Self.springBoardTeardownCooldown
            )
            if remaining > 0 {
                debug(
                    .liveActivity,
                    "Waiting \(String(format: "%.2f", remaining))s for SpringBoard teardown before starting Live Activity"
                )
                try? await Task.sleep(for: .seconds(remaining))
                guard !Task.isCancelled,
                      isAuthorized(),
                      (state.privacy != nil) == PrivacyPreference.displayEnabled,
                      currentActivity == nil
                else { return }
                guard LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
                    allowBackgroundRequest: allowBackgroundRequest,
                    startedRecreationInForeground: startedRecreationInForeground,
                    isAppActive: UIApplication.shared.applicationState == .active
                ) else {
                    debug(.liveActivity, "Deferred Live Activity creation until app becomes active")
                    return
                }
            }
            do {
                guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
                // Rotate random cover seed only when creating a fresh Live Activity lifecycle so dedup stays intact.
                let nextSeed = self.coverSessionSeed &+ 1
                self.coverSessionSeed = nextSeed
                UserDefaults.standard.set(nextSeed, forKey: PrivacyPreference.coverSeedKey)
                let startState = state.privacy.map { _ in
                    LiveActivityAttributes.ContentState(
                        unit: state.unit, bg: state.bg, glucose: state.glucose, direction: state.direction,
                        change: state.change, date: state.date, highGlucose: state.highGlucose, lowGlucose: state.lowGlucose,
                        target: state.target, glucoseColorScheme: state.glucoseColorScheme,
                        useDetailedViewIOS: state.useDetailedViewIOS, useDetailedViewWatchOS: state.useDetailedViewWatchOS,
                        simpleViewStyle: state.simpleViewStyle, detailedViewState: state.detailedViewState,
                        isInitialState: state.isInitialState,
                        privacy: state.privacy?.replacingCoverPreset(
                            PrivacyCoverMode.resolvedPreset(
                                mode: .stored(),
                                selected: PrivacyCoverMode.storedPreset(),
                                seed: nextSeed
                            )
                        ),
                        glucoseMeasuredAt: state.glucoseMeasuredAt
                    )
                } ?? state
                let activity = try Activity.request(
                    attributes: LiveActivityAttributes(startDate: Date.now),
                    content: ActivityContent(state: startState, staleDate: staleDate),
                    pushType: nil
                )
                currentActivity = ActiveActivity(activity: activity)
                lastPublished = (activity.id, startState, staleDate)
                lastAlarmKitEndedAt = nil
                observeState(of: activity)
                recordPublication()
                info(.liveActivity, "Started Live Activity \(activity.id)")
            } catch {
                warning(.liveActivity, "Starting Live Activity failed, will retry on next update", error: error)
                currentActivity = nil
                lastPublished = nil
            }
        }
    }

    /// Ends the current live activity and ensures that all unknown activities are terminated.
    @MainActor private func endActivity(isAuthorized: @escaping @MainActor () -> Bool = { true }) async {
        guard isAuthorized() else { return }
        stateObserverTask?.cancel()
        stateObserverTask = nil
        lastPublished = nil
        // Freeze the typed snapshot before the first suspension. Never sweep a newly started activity.
        let targets = LiveActivityLifecycle.targets(
            current: currentActivity?.activity, existing: Activity<LiveActivityAttributes>.activities, id: \.id
        )
        for activity in targets {
            guard isAuthorized() else { return }
            debug(.liveActivity, "Ending Live Activity \(activity.id)")
            await activity.end(nil, dismissalPolicy: .immediate)
            if currentActivity?.activity.id == activity.id { currentActivity = nil }
        }
        if !targets.isEmpty {
            lastActivityEndedAt = Date()
            info(.liveActivity, "All Live Activities ended")
        }
    }

    enum RestartError: LocalizedError {
        case disabledOrUnauthorized
        case noFreshGlucose
        case startFailed

        var errorDescription: String? {
            switch self {
            case .disabledOrUnauthorized:
                return String(localized: "Live Activities are disabled or not authorized.")
            case .noFreshGlucose:
                return String(localized: "No recent glucose data available to start Live Activity.")
            case .startFailed:
                return String(localized: "Live Activity could not be started.")
            }
        }
    }

    /// Manually tears down and rebuilds the Live Activity from in-app Settings or Emergency Recovery.
    @MainActor func rebuildActivityNow() async throws {
        try await restartActivityFromLiveActivityIntent()
    }

    /// Re-mounts the Live Activity with a fresh Activity ID inside a LiveActivityIntent (e.g. AlarmKit Stop)
    /// so iOS 26 SpringBoard cannot leave the prior activity hidden behind a dismissed alarm slot.
    @MainActor func reattachAfterAlarmKitFromIntent() async {
        guard settings.useLiveActivity, systemEnabled, activityAuthorizationInfo.areActivitiesEnabled else { return }
        lastAlarmKitEndedAt = Date()
        try? await Task.sleep(for: Self.alarmKitSettleGrace)
        guard !Task.isCancelled, settings.useLiveActivity, systemEnabled, activityAuthorizationInfo.areActivitiesEnabled else {
            return
        }
        var bgTaskID = startBackgroundTask(withName: "Reattach Live Activity After Alarm")
        defer {
            if bgTaskID != .invalid {
                endBackgroundTaskSafely(&bgTaskID, taskName: "Reattach Live Activity After Alarm")
            }
        }
        do {
            info(.liveActivity, "Reattaching Live Activity after AlarmKit stop")
            try await restartActivityFromLiveActivityIntent()
        } catch {
            warning(.liveActivity, "Reattaching Live Activity after AlarmKit stop failed", error: error)
        }
    }

    /// Restarts the live activity from a Live Activity Intent, serializing with `pushTask`
    /// and prefetching snapshot data before tearing down the existing Live Activity.
    @MainActor func restartActivityFromLiveActivityIntent() async throws {
        while let existing = pushTask {
            await existing.value
        }

        var capturedError: Error?
        let restartTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                guard let authorized = await self.prepareActivity() else {
                    throw RestartError.disabledOrUnauthorized
                }
                await self.loadGlucose(schedule: false)
                await self.loadDetermination(schedule: false)
                await self.loadOverrides(schedule: false)
                await self.loadTempTarget(schedule: false)
                self.data.iob = self.iobService.currentIOB
                self.data.widgetItems = UserDefaults.standard.loadLiveActivityOrderFromUserDefaults()
                    ?? LiveActivityAttributes.LiveActivityItem.defaultItems

                guard PrivacyPreference.displayEnabled || !(self.data.glucoseFromPersistence?.isEmpty ?? true) else {
                    throw RestartError.noFreshGlucose
                }
                guard authorized(), !Task.isCancelled else {
                    throw RestartError.disabledOrUnauthorized
                }

                await self.endActivity(isAuthorized: authorized)

                for _ in 0 ..< 10 {
                    guard authorized(), !Task.isCancelled else { return }
                    if (self.currentActivity == nil || self.currentActivity?.activity.activityState == .ended) &&
                        !Activity<LiveActivityAttributes>.activities.contains(where: { $0.activityState != .ended && $0.activityState != .dismissed })
                    {
                        break
                    }
                    debug(.liveActivity, "Waiting for Live Activity to end")
                    try? await Task.sleep(for: .milliseconds(200))
                }

                // Wait only the remaining teardown cooldown so iOS has released the previous slot.
                let remaining = LiveActivityLifecycle.cooldownRemaining(
                    since: self.lastActivityEndedAt,
                    cooldown: Self.springBoardTeardownCooldown
                )
                if remaining > 0 {
                    debug(.liveActivity, "Waiting \(String(format: "%.2f", remaining))s for iOS to clean up the ended Live Activity")
                    try? await Task.sleep(for: .seconds(remaining))
                }

                guard authorized(), !Task.isCancelled else {
                    throw RestartError.disabledOrUnauthorized
                }
                await self.pushContent(glucose: self.data.glucoseFromPersistence, isAuthorized: authorized, allowBackgroundRequest: true)
                guard self.currentActivity != nil else {
                    throw RestartError.startFailed
                }
                info(.liveActivity, "Restarted Live Activity from shortcut")
            } catch {
                capturedError = error
            }
        }
        pushTask = restartTask
        await restartTask.value
        if pushTask == restartTask {
            pushTask = nil
            if hasPendingPush && !Task.isCancelled {
                schedulePush(
                    immediate: pendingImmediate,
                    forceRefresh: pendingForceRefresh,
                    forceRecreate: pendingForceRecreate
                )
            }
        }
        if let capturedError {
            throw capturedError
        }
    }
}

@available(iOS 16.2, *) extension LiveActivityManager {
    @MainActor func refreshCurrentContent(isAuthorized: @escaping @MainActor () -> Bool) async {
        guard isAuthorized(), let authorized = await prepareActivity() else { return }
        do {
            try await AuthorizedSnapshot.publish(fetch: { try await self.fetchAndMapGlucose() },
                isAuthorized: { authorized() && isAuthorized() }, commit: { snapshot, authorized in
                    await self.pushContent(glucose: snapshot, isAuthorized: authorized)
                })
        } catch { warning(.liveActivity, "Recovery snapshot fetch failed", error: error) }
    }

    @MainActor func pushCurrentContent(forceRefresh: Bool = false, forceRecreate: Bool = false) async {
        guard let authorized = await prepareActivity() else { return }
        await pushContent(
            glucose: data.glucoseFromPersistence,
            isAuthorized: authorized,
            forceRefresh: forceRefresh,
            forceRecreate: forceRecreate
        )
    }

    /// Recovery snapshots stay local: they cannot trigger an observer-owned unguarded publication.
    @MainActor private func pushContent(
        glucose: [GlucoseData]?,
        isAuthorized: @escaping @MainActor () -> Bool,
        allowBackgroundRequest: Bool = false,
        forceRefresh: Bool = false,
        forceRecreate: Bool = false
    ) async {
        guard isAuthorized() else { return }
        guard let glucose, let bg = glucose.first else {
            if PrivacyPreference.displayEnabled {
                let previous = currentActivity?.activity.content.state ?? Activity<LiveActivityAttributes>.activities.first?.content.state
                await pushUpdate(
                    .privateFallback(previous: previous, settings: settings, coverSeed: coverSessionSeed),
                    isAuthorized: isAuthorized,
                    allowBackgroundRequest: allowBackgroundRequest,
                    forceRefresh: forceRefresh,
                    forceRecreate: forceRecreate
                )
            }
            debug(.liveActivity, "Live Activity not updated, no glucose available")
            return
        }
        let prevGlucose = glucose.dropFirst().first

        let previousPrivacy = currentActivity?.activity.content.state.privacy
            ?? Activity<LiveActivityAttributes>.activities.first?.content.state.privacy
        var recoveredAt: Date?
        if let receipt = recoveredGridReceipt, receipt.measuredAt == bg.date {
            recoveredAt = receipt.receivedAt
        } else if previousPrivacy?.measuredAt == bg.date {
            // Reusing the same reading for a setting/algorithm update must retain, not restart, its deadline.
            recoveredAt = previousPrivacy?.recoveredAt
        }
        let content = LiveActivityAttributes.ContentState(
            new: bg,
            prev: prevGlucose,
            units: settings.units,
            chart: glucose,
            settings: settings,
            determination: data.determination,
            iob: data.iob,
            override: data.override,
            tempTarget: data.tempTarget,
            widgetItems: data.widgetItems,
            privateRecoveredAt: recoveredAt,
            privateCoverSeed: coverSessionSeed
        )

        await pushUpdate(
            content,
            isAuthorized: isAuthorized,
            allowBackgroundRequest: allowBackgroundRequest,
            forceRefresh: forceRefresh,
            forceRecreate: forceRecreate
        )
    }

    @MainActor private func recordPublication() {
        guard Date().timeIntervalSince(lastPublicationEvent) >= 300 else { return }
        lastPublicationEvent = Date()
        DiagnosticEventStore.shared.record(feature: "privacy", stage: "activity", outcome: "published")
    }
}
