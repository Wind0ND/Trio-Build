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
}

@available(iOS 16.2, *) private struct ActiveActivity {
    let activity: Activity<LiveActivityAttributes>

    /// Determines if the current activity needs to be recreated.
    ///
    /// Private content can refresh an expired reading in place; a stale flag alone need not recreate its activity.
    func needsRecreation(updatingPrivateContent: Bool) -> Bool {
        switch activity.activityState {
        case .dismissed,
             .ended:
            return true
        case .stale:
            if !updatingPrivateContent { return true }
        case .active:
            break
        @unknown default:
            return true
        }
        return -activity.attributes.startDate.timeIntervalSinceNow > TimeInterval(60 * 60)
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
    private var currentActivity: ActiveActivity?
    @MainActor private lazy var lifecycle = LiveActivityLifecycle()

    private var data = LiveActivityData()
    private var recoveredGridReceipt: (measuredAt: Date, receivedAt: Date)?
    private var lastPublicationEvent = Date.distantPast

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
        data.objectWillChange.sink { [weak self] in
            Task { @MainActor in
                // by the time this runs, the object change is done, so we see the new data here
                await self?.pushCurrentContent()
            }
        }.store(in: &subscriptions)
        loadInitialData()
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
                await self.pushCurrentContent()
            }
        }
        notificationCenter
            .addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil) { [weak self] _ in
                Task { @MainActor in
                    await self?.pushCurrentContent()
                }
            }
        notificationCenter
            .addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil) { [weak self] _ in
                Task { @MainActor in
                    await self?.pushCurrentContent()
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
        Task { @MainActor in await self.pushCurrentContent() }
    }

    /// Called when the app settings change.
    ///
    /// This method triggers an update to the live activity content state based on the new settings.
    /// - Parameter _: The updated `TrioSettings`.
    func settingsDidChange(_: TrioSettings) {
        Task { @MainActor in
            await self.pushCurrentContent()
        }
    }

    /// Registers handlers for Core Data changes related to overrides, glucose readings, and determinations.
    private func registerHandler() {
        coreDataPublisher?.filteredByEntityName("OverrideStored").sink { [weak self] _ in
            Task { await self?.loadOverrides() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("TempTargetStored").sink { [weak self] _ in
            Task { await self?.loadTempTarget() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("GlucoseStored").sink { [weak self] _ in
            Task { await self?.loadGlucose() }
        }.store(in: &subscriptions)

        coreDataPublisher?.filteredByEntityName("OrefDetermination")
            .debounce(for: .seconds(2), scheduler: DispatchQueue.global(qos: .utility))
            .sink { [weak self] _ in
                Task { await self?.loadDetermination() }
            }.store(in: &subscriptions)

        iobService.iobPublisher
            .debounce(for: .seconds(2), scheduler: DispatchQueue.global(qos: .utility))
            .sink { [weak self] _ in
                self?.data.iob = self?.iobService.currentIOB
            }.store(in: &subscriptions)
    }

    /// Fetches and maps new determination data and updates the live activity content state.
    private func loadDetermination() async {
        do {
            data.determination = try await fetchAndMapDetermination()
        } catch {
            warning(.liveActivity, "Fetching determination for Live Activity failed", error: error)
        }
    }

    /// Fetches and maps override data and updates the live activity content state.
    private func loadOverrides() async {
        do {
            data.override = try await fetchAndMapOverride()
        } catch {
            warning(.liveActivity, "Fetching override for Live Activity failed", error: error)
        }
    }

    /// Fetches and maps temp target data and updates the live activity content state.
    private func loadTempTarget() async {
        do {
            data.tempTarget = try await fetchAndMapTempTarget()
        } catch {
            warning(.liveActivity, "Fetching temp target for Live Activity failed", error: error)
        }
    }

    /// Handles changes to the live activity order.
    ///
    /// Loads widget items from user defaults and triggers an update to the live activity order.
    @objc private func loadWidgetItems() {
        data.widgetItems = UserDefaults.standard.loadLiveActivityOrderFromUserDefaults() ?? LiveActivityAttributes
            .LiveActivityItem.defaultItems
    }

    /// Sets up the array of glucose data from persistent storage and triggers an update to the live activity.
    @MainActor private func loadGlucose() async {
        do {
            data.glucoseFromPersistence = try await fetchAndMapGlucose()
        } catch {
            warning(.liveActivity, "Fetching glucose for Live Activity failed", error: error)
        }
    }

    private func loadInitialData() {
        Task { @MainActor in
            // Clean up activities left by the previous process even if the first Core Data fetch fails.
            _ = await self.prepareActivity()
            await self.loadGlucose()
            await self.loadOverrides()
            await self.loadTempTarget()
            await self.loadDetermination()
            self.loadWidgetItems()
        }
    }

    /// Reconcile immediately on revocation, even if there are no more CGM updates.
    private func monitorForLiveActivityAuthorizationChanges() {
        Task { @MainActor [weak self, activityAuthorizationInfo] in
            for await activityState in activityAuthorizationInfo.activityEnablementUpdates {
                guard let self else { return }
                guard activityState != self.systemEnabled else { continue }
                self.systemEnabled = activityState
                await self.pushCurrentContent()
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

    /// Pushes an update to the live activity with the specified content state.
    ///
    /// If an existing activity requires recreation or is outdated, this method ends it and starts a new one.
    /// Otherwise, it updates the current live activity.
    ///
    /// - Parameter state: The new content state to push to the live activity.
    @MainActor private func pushUpdate(_ state: LiveActivityAttributes.ContentState,
                                      isAuthorized: @escaping @MainActor () -> Bool) async {
        guard isAuthorized() else { return }
        // Reject an older queued update after the user switches display mode.
        guard (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
        if currentActivity == nil {
            // try to restore an existing activity
            currentActivity = Activity<LiveActivityAttributes>.activities
                .filter { $0.activityState != .ended && $0.activityState != .dismissed }
                .max { $0.attributes.startDate < $1.attributes.startDate }.map {
                    ActiveActivity(activity: $0)
                }

            if let currentActivity {
                debug(.liveActivity, "Restored Live Activity \(currentActivity.activity.id)")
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
        if let currentActivity {
            if currentActivity.needsRecreation(updatingPrivateContent: state.privacy != nil),
               UIApplication.shared.applicationState == .active {
                debug(.liveActivity, "Recreating Live Activity \(currentActivity.activity.id)")
                await endActivity(isAuthorized: isAuthorized)
                guard isAuthorized() else { return }
                // After endActivity(), currentActivity is guaranteed to be nil
                // No recursive task, but explicitly restart
                debug(.liveActivity, "Pushing update after recreation")
                await pushUpdate(state, isAuthorized: isAuthorized)
            } else {
                let content = ActivityContent(
                    state: state,
                    staleDate: state.privacy?.staleDate ?? min(state.glucoseMeasuredAt ?? state.date ?? Date.now, Date.now).addingTimeInterval(300)
                )
                // Before the update, check if currentActivity is still valid
                if let stillCurrent = self.currentActivity, stillCurrent.activity.id == currentActivity.activity.id {
                    guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
                    debug(.liveActivity, "Updating Live Activity \(stillCurrent.activity.id)")
                    await stillCurrent.activity.update(content)
                    guard isAuthorized(), self.currentActivity?.activity.id == stillCurrent.activity.id else { return }
                    recordPublication()
                } else {
                    debug(.liveActivity, "Update skipped, activity changed during push")
                }
            }
        } else {
            // ... Activity is newly created ...
            do {
                let expired = ActivityContent(
                    state: LiveActivityAttributes
                        .ContentState(
                            unit: settings.units.rawValue,
                            bg: "--",
                            glucose: nil,
                            direction: nil,
                            change: "--",
                            date: Date.now,
                            highGlucose: settings.high,
                            lowGlucose: settings.low,
                            target: data.determination?.target ?? 100 as Decimal,
                            glucoseColorScheme: settings.glucoseColorScheme.rawValue,
                            useDetailedViewIOS: false,
                            useDetailedViewWatchOS: false,
                            simpleViewStyle: LiveActivityAttributes.SimpleViewStyle(settings: settings),
                            detailedViewState: LiveActivityAttributes.ContentAdditionalState(
                                chart: [],
                                rotationDegrees: 0,
                                cob: 0,
                                iob: 0,
                                tdd: 0,
                                isOverrideActive: false,
                                overrideName: "",
                                overrideDate: Date.now,
                                overrideDuration: 0,
                                overrideTarget: 0,
                                isTempTargetActive: false,
                                tempTargetName: "",
                                tempTargetDate: Date.now,
                                tempTargetDuration: 0,
                                tempTargetTarget: 0,
                                widgetItems: [],
                                minForecast: [],
                                maxForecast: [],
                                forecastLines: [],
                                forecastDisplayType: ForecastDisplayType.cone.rawValue
                            ),
                            isInitialState: true,
                            privacy: PrivacyPreference.displayEnabled ? PrivacyActivityState(
                                readings: [], now: Date(),
                                cover: UserDefaults.standard.data(forKey: PrivacyPreference.coverKey)
                            ) : nil
                        ),
                    staleDate: Date.now.addingTimeInterval(60)
                )

                // A private start already has a sanitized snapshot. Do not briefly publish an empty ring first.
                let initialContent = state.privacy != nil
                    ? ActivityContent(state: state, staleDate: state.privacy?.staleDate)
                    : expired
                guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
                let activity = try Activity.request(
                    attributes: LiveActivityAttributes(startDate: Date.now),
                    content: initialContent,
                    pushType: nil
                )
                currentActivity = ActiveActivity(activity: activity)
                recordPublication()
                info(.liveActivity, "Started Live Activity \(activity.id)")

                // Update the newly created activity with actual data
                let updateContent = ActivityContent(
                    state: state,
                    staleDate: state.privacy?.staleDate ?? min(state.glucoseMeasuredAt ?? state.date ?? Date.now, Date.now).addingTimeInterval(300)
                )
                guard isAuthorized(), (state.privacy != nil) == PrivacyPreference.displayEnabled else { return }
                await activity.update(updateContent)
                debug(.liveActivity, "Set initial content for Live Activity \(activity.id)")
            } catch {
                warning(.liveActivity, "Starting Live Activity failed, will retry on next update", error: error)
                // Reset currentActivity on error to allow retry on next update
                currentActivity = nil
            }
        }
    }

    /// Ends the current live activity and ensures that all unknown activities are terminated.
    @MainActor private func endActivity(isAuthorized: @escaping @MainActor () -> Bool = { true }) async {
        guard isAuthorized() else { return }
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
        if !targets.isEmpty { info(.liveActivity, "All Live Activities ended") }
    }

    /// Restarts the live activity from a Live Activity Intent.
    ///
    /// This method mimics xdrip's `restartActivityFromLiveActivityIntent()` behavior by verifying that a valid content state
    /// exists,
    /// ending the current live activity, and starting a new one using the current state.
    @MainActor func restartActivityFromLiveActivityIntent() async {
        guard let authorized = await prepareActivity() else { return }
        await endActivity(isAuthorized: authorized)

        while (currentActivity != nil && currentActivity!.activity.activityState != .ended) || Activity<LiveActivityAttributes>
            .activities.contains(where: { $0.activityState != .ended })
        {
            guard authorized(), !Task.isCancelled else { return }
            debug(.liveActivity, "Waiting for Live Activity to end")
            try? await Task.sleep(nanoseconds: 200_000_000) // 0.2s sleep
        }

        // Add additional delay to ensure iOS has fully cleaned up the previous activity
        debug(.liveActivity, "Waiting for iOS to clean up the ended Live Activity")
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1s additional delay

        guard authorized(), !Task.isCancelled else { return }
        await pushContent(glucose: data.glucoseFromPersistence, isAuthorized: authorized)

        info(.liveActivity, "Restarted Live Activity from shortcut")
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

    @MainActor func pushCurrentContent() async {
        guard let authorized = await prepareActivity() else { return }
        await pushContent(glucose: data.glucoseFromPersistence, isAuthorized: authorized)
    }

    /// Recovery snapshots stay local: they cannot trigger an observer-owned unguarded publication.
    @MainActor private func pushContent(glucose: [GlucoseData]?, isAuthorized: @escaping @MainActor () -> Bool) async {
        guard isAuthorized() else { return }
        guard let glucose, let bg = glucose.first else {
            if PrivacyPreference.displayEnabled {
                let previous = currentActivity?.activity.content.state ?? Activity<LiveActivityAttributes>.activities.first?.content.state
                await pushUpdate(.privateFallback(previous: previous, settings: settings), isAuthorized: isAuthorized)
            }
            debug(.liveActivity, "Live Activity not updated, no glucose available")
            return
        }
        let prevGlucose = glucose.dropFirst().first

        guard data.determination != nil || PrivacyPreference.displayEnabled else {
            debug(.liveActivity, "Live Activity not updated, no determination available")
            return
        }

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
            privateRecoveredAt: recoveredAt
        )

        await pushUpdate(content, isAuthorized: isAuthorized)
    }

    @MainActor private func recordPublication() {
        guard Date().timeIntervalSince(lastPublicationEvent) >= 300 else { return }
        lastPublicationEvent = Date()
        DiagnosticEventStore.shared.record(feature: "privacy", stage: "activity", outcome: "published")
    }
}
