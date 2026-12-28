import CryptoKit
import Foundation
import HiroCore
import LoopKit
import MedtrumKit
import MedtrumLifecycleKit
import UIKit

/// Event-driven coordinator for Medtrum short-temp cancellation protection alarms.
/// Alarm tickets and driver commands keep separate durable ownership; no sound action unlocks delivery.
@MainActor final class HiroBasalPulseAlarms {
    static let shared = HiroBasalPulseAlarms()
    private typealias Ticket = MedtrumShortTempAlarmOwnership.Ticket

    private struct Saved: Codable {
        var ownership = MedtrumShortTempAlarmOwnership()
        var scopes: [UUID: String] = [:]
    }

    private static let storeKey = "hiro.shortTemp.protectedAlarms.v2"
    private let readiness = MedtrumShortTempAlarmReadiness()
    private let scheduler = CriticalAlertAlarmScheduler.shared
    private let systemObserverID = UUID()
    private let reminderInterval: TimeInterval = 60

    private var saved = Saved()
    private weak var manager: MedtrumPumpManager?
    private var attachedIdentity: ObjectIdentifier?
    private var preparing = Set<UUID>()
    private var busy = Set<UUID>()
    private var inFlight = Set<UUID>()
    private var reconcileTask: Task<Void, Never>?
    private var activeObserver: NSObjectProtocol?
    private var issue: ((Alert) -> Void)?
    private var retract: ((Alert.Identifier) -> Void)?

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.storeKey),
           let restored = try? JSONDecoder().decode(Saved.self, from: data) {
            saved = restored
        }
        activeObserver = Foundation.NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.reconcile() }
        }
        scheduler.addSystemUpdateObserver(id: systemObserverID) { [weak self] in
            self?.reconcile()
        }
        refreshReadiness()
        scheduleNextReconcileIfNeeded()
    }

    private func persist(refresh: Bool = true) {
        let known = Set(saved.ownership.commandIDs)
        saved.scopes = saved.scopes.filter { known.contains($0.key) }
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: Self.storeKey)
        }
        if refresh { refreshReadiness() }
        scheduleNextReconcileIfNeeded()
    }

    private static func scope(_ pump: MedtrumPumpManager) -> String {
        SHA256.hash(data: pump.shortTempAlarmScope).map { String(format: "%02x", $0) }.joined()
    }

    private static func identifier(command: UUID, ticket: UUID? = nil) -> Alert.Identifier {
        Alert.Identifier(
            managerIdentifier: "Medtrum",
            alertIdentifier: "com.nightscout.medtrumkit.short-temp-cancel." +
                command.uuidString + (ticket.map { "." + $0.uuidString } ?? ".notice")
        )
    }

    private static func alert(command: UUID, ticket: UUID? = nil, audible: Bool = true, companion: Bool = false) -> Alert {
        let content = Alert.Content(
            title: String(localized: "Temporary delivery needs attention"),
            body: companion
                ? String(localized: "The pulse ended but its follow-up basal could not be confirmed. Open hiro and check the pump.")
                : String(localized: "Temporary basal cancellation has not been confirmed. Open hiro and check the pump connection and delivery status."),
            acknowledgeActionButtonLabel: String(localized: "View status")
        )
        return Alert(
            identifier: identifier(command: command, ticket: ticket),
            foregroundContent: content,
            backgroundContent: content,
            trigger: .immediate,
            interruptionLevel: .critical,
            sound: audible ? .sound(name: "honk.caf") : nil
        )
    }

    private static func alarmID(_ ticket: Ticket) -> UUID {
        CriticalAlertAlarmScheduler.alarmID(for: identifier(command: ticket.commandID, ticket: ticket.id))
    }

    var activeProtectedAlarmIDs: Set<UUID> {
        var ids = Set<UUID>()
        for command in saved.ownership.commandIDs where !saved.ownership.isResolved(command) {
            for ticket in saved.ownership.activeTickets(command) {
                ids.insert(Self.alarmID(ticket))
            }
        }
        return ids
    }

    private func actualTickets(_ command: UUID, in ids: Set<UUID>, futureOnly: Bool) -> [Ticket] {
        let now = Date()
        return saved.ownership.activeTickets(command).filter {
            (!futureOnly || $0.deadline > now) && ids.contains(Self.alarmID($0))
        }
    }

    private func refreshReadiness() {
        let hasActiveCommands = saved.ownership.commandIDs.contains { !saved.ownership.isResolved($0) }
        guard hasActiveCommands else {
            readiness.replace(authorized: scheduler.isAuthorizedAndAvailable, deadlines: [:])
            return
        }
        refreshReadiness(using: scheduler.shortTempAlarmIDs())
    }

    private func refreshReadiness(using ids: Set<UUID>?) {
        var deadlines: [UUID: Date] = [:]
        if let ids {
            for command in saved.ownership.commandIDs where !saved.ownership.isResolved(command) {
                let tickets = actualTickets(command, in: ids, futureOnly: true)
                if tickets.count >= 2 { deadlines[command] = tickets.map(\.deadline).min() }
            }
        }
        readiness.replace(authorized: ids != nil, deadlines: deadlines)
    }

    func attach(
        _ pump: MedtrumPumpManager,
        issueAlert: @escaping (Alert) -> Void,
        retractAlert: @escaping (Alert.Identifier) -> Void
    ) {
        let identity = ObjectIdentifier(pump)
        if attachedIdentity != identity {
            preparing.removeAll()
        }
        manager = pump
        attachedIdentity = identity
        issue = issueAlert
        retract = retractAlert
        let gate = readiness

        pump.shortTempBasalAlarmIsValid = { gate.permits($0) }
        pump.shortTempBasalAlarmDidEnterDriver = { [weak self] command in
            Task { @MainActor in self?.preparing.remove(command) }
        }
        pump.armShortTempBasalAlarm = { [weak self, weak pump] command, deadline, completion in
            Task { @MainActor in
                guard let self, let pump, self.manager === pump, self.attachedIdentity == identity else {
                    completion(false)
                    return
                }
                self.preparing.insert(command)
                self.saved.scopes[command] = Self.scope(pump)
                let accepted = await self.ensureGuards(command, firstDeadline: deadline)
                guard self.manager === pump, self.attachedIdentity == identity else {
                    self.preparing.remove(command)
                    self.resolve(command)
                    completion(false)
                    return
                }
                let permitted = accepted && self.readiness.permits(command)
                if !permitted {
                    self.preparing.remove(command)
                }
                completion(permitted)
            }
        }
        pump.retireShortTempBasalAlarm = { [weak self] command in
            Task { @MainActor in self?.resolve(command) }
        }
        pump.reportShortTempBasalFailure = { [weak self] command in
            Task { @MainActor in await self?.failure(command) }
        }
        pump.reportBasalPulseCompanionFailure = { [weak self] command in
            Task { @MainActor in await self?.failure(command, companion: true) }
        }
        pump.markShortTempAlarmsAttached()
        reconcile()
    }

    private func remove(_ ticket: Ticket) {
        guard scheduler.cancelAlarm(for: Self.identifier(command: ticket.commandID, ticket: ticket.id)) else {
            saved.ownership.requestCleanup(ticket)
            persist()
            return
        }
        saved.ownership.cancelled(ticket)
        persist()
    }

    private func schedule(_ command: UUID, at deadline: Date) async -> Ticket? {
        guard scheduler.isAuthorizedAndAvailable, deadline > Date(),
              let ticket = saved.ownership.reserve(commandID: command, deadline: deadline) else { return nil }
        inFlight.insert(ticket.id)
        persist()
        let accepted = await scheduler.prearmShortTemp(Self.alert(command: command, ticket: ticket.id), at: deadline)
        inFlight.remove(ticket.id)
        if accepted, saved.ownership.accept(ticket) {
            persist()
            return ticket
        }
        // A late OS acceptance never resurrects a closed command. Cleanup is durable and retryable.
        remove(ticket)
        return nil
    }

    private func ensureGuards(_ command: UUID, firstDeadline: Date, alreadyBusy: Bool = false) async -> Bool {
        guard !saved.ownership.isResolved(command),
              alreadyBusy || !busy.contains(command),
              scheduler.isAuthorizedAndAvailable else {
            if alreadyBusy { busy.remove(command) }
            return false
        }
        busy.insert(command)
        defer {
            busy.remove(command)
            scheduleNextReconcileIfNeeded()
        }

        let boundary = max(max(firstDeadline, saved.ownership.nextWarningNotBefore(command) ?? firstDeadline), Date().addingTimeInterval(2))
        guard let ids = scheduler.shortTempAlarmIDs() else {
            refreshReadiness(using: nil)
            return false
        }
        var future = actualTickets(command, in: ids, futureOnly: true).filter { $0.deadline >= boundary.addingTimeInterval(-2) }
        if future.isEmpty {
            guard let first = await schedule(command, at: boundary) else { return false }
            future = [first]
            // The new alarm must be confirmed present before removing older tickets.
            guard let current = scheduler.shortTempAlarmIDs(), current.contains(Self.alarmID(first)) else {
                refreshReadiness(using: nil)
                return false
            }
            for older in actualTickets(command, in: current, futureOnly: true) where older.id != first.id && older.deadline < boundary {
                remove(older)
            }
        }
        if future.count < 2 {
            let backupAt = max(boundary, future.map(\.deadline).max() ?? boundary).addingTimeInterval(reminderInterval)
            guard await schedule(command, at: backupAt) != nil else { return false }
        }
        // Retain the newest sounding ticket and future guards without exhausting OS alarm quotas.
        for older in saved.ownership.supersededElapsedTickets(command, at: Date()) {
            remove(older)
        }
        refreshReadiness()
        return readiness.permits(command)
    }

    private func resolve(_ command: UUID) {
        preparing.remove(command)
        let tickets = saved.ownership.resolve(command)
        persist() // Tombstone before OS cancellation callbacks arrive.
        for ticket in tickets { remove(ticket) }
        retract?(Self.identifier(command: command))
        if manager?.shortTempAlarmRequests.isEmpty == true {
            for suffix in ["", ".companion"] {
                retract?(Alert.Identifier(managerIdentifier: "Medtrum", alertIdentifier: "com.nightscout.medtrumkit.short-temp-cancel" + suffix))
            }
        }
    }

    private func failure(_ command: UUID, companion: Bool = false) async {
        guard !saved.ownership.isResolved(command) else { return }
        if let pump = manager, saved.scopes[command] == nil {
            saved.scopes[command] = Self.scope(pump)
        }
        let urgentAt = max(Date().addingTimeInterval(2), saved.ownership.nextWarningNotBefore(command) ?? .distantPast)
        let urgent = await schedule(command, at: urgentAt)
        if let urgent, let ids = scheduler.shortTempAlarmIDs(), ids.contains(Self.alarmID(urgent)) {
            let backups = actualTickets(command, in: ids, futureOnly: true).filter {
                $0.id != urgent.id && $0.deadline >= Date().addingTimeInterval(45)
            }
            if !backups.isEmpty {
                for old in actualTickets(command, in: ids, futureOnly: false)
                where old.id != urgent.id && !backups.contains(where: { $0.id == old.id }) {
                    remove(old)
                }
            }
        }
        _ = await ensureGuards(command, firstDeadline: Date().addingTimeInterval(2))
        guard !saved.ownership.isResolved(command) else { return }
        let systemHasAudio = scheduler.shortTempAlarmIDs().map {
            !actualTickets(command, in: $0, futureOnly: false).isEmpty
        } ?? false
        issue?(Self.alert(command: command, audible: !systemHasAudio, companion: companion))
    }

    /// An unreadable snapshot invalidates the write gate without retiring alarm ownership.
    /// A confirmed absence only cleans up local bookkeeping. Never re-query and cancel a live alarm.
    nonisolated static func confirmedMissing(_ alarmID: UUID, in ids: Set<UUID>?) -> Bool {
        ids?.contains(alarmID) == false
    }

    private func reconcile() {
        for ticket in saved.ownership.cleanupTickets where !inFlight.contains(ticket.id) {
            remove(ticket)
        }
        let requests = manager?.shortTempAlarmRequests ?? []
        guard !saved.ownership.commandIDs.isEmpty || !requests.isEmpty else {
            refreshReadiness()
            scheduleNextReconcileIfNeeded()
            return
        }
        let ids = scheduler.shortTempAlarmIDs()
        refreshReadiness(using: ids)
        guard let ids else {
            scheduleNextReconcileIfNeeded()
            return
        }

        var changed = false
        for command in saved.ownership.commandIDs {
            for ticket in saved.ownership.activeTickets(command) where !inFlight.contains(ticket.id) {
                let id = Self.alarmID(ticket)
                guard Self.confirmedMissing(id, in: ids) else { continue }
                saved.ownership.cancelled(ticket)
                HiroAlertJournal.shared.resolve(id: id)
                changed = true
            }
        }
        if changed { persist(refresh: false) }

        if let pump = manager {
            let scope = Self.scope(pump)
            for command in saved.ownership.commandIDs where !saved.ownership.isResolved(command) {
                let sameScope = saved.scopes[command] == scope
                if !preparing.contains(command),
                   !requests.contains(where: { $0.commandID == command }),
                   (sameScope ? pump.canRetireOrphanShortAlarm(command) : !pump.status.deliveryIsUncertain)
                {
                    resolve(command)
                }
            }
            for request in requests {
                guard !busy.contains(request.commandID), !saved.ownership.isResolved(request.commandID) else { continue }
                saved.scopes[request.commandID] = scope
                if actualTickets(request.commandID, in: ids, futureOnly: true).count < 2 {
                    busy.insert(request.commandID)
                    Task { @MainActor [weak self] in
                        _ = await self?.ensureGuards(request.commandID, firstDeadline: request.deadline, alreadyBusy: true)
                    }
                }
            }
        }
        scheduleNextReconcileIfNeeded()
    }

    private func scheduleNextReconcileIfNeeded() {
        reconcileTask?.cancel()
        reconcileTask = nil

        let delay: TimeInterval?
        if !saved.ownership.cleanupTickets.isEmpty {
            delay = 5
        } else {
            let unresolved = saved.ownership.commandIDs.filter { !saved.ownership.isResolved($0) }
            let requests = manager?.shortTempAlarmRequests ?? []
            if unresolved.isEmpty && requests.isEmpty {
                delay = nil
            } else {
                let now = Date()
                let futureDeadlines = unresolved.flatMap { saved.ownership.activeTickets($0) }
                    .map(\.deadline)
                    .filter { $0 > now }
                if let earliest = futureDeadlines.min() {
                    delay = max(2, min(earliest.timeIntervalSinceNow - 15, 30))
                } else {
                    delay = 5
                }
            }
        }

        guard let delay else { return }
        reconcileTask = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .seconds(delay)) }
            catch { return }
            guard !Task.isCancelled else { return }
            self?.reconcile()
        }
    }

    /// The system already stopped this ticket. Keep other accepted tickets while adding its successor.
    func stopped(_ identifier: Alert.Identifier) async -> Bool {
        let owner = saved.ownership.commandIDs.first { command in
            Self.identifier(command: command) == identifier || saved.ownership.activeTickets(command).contains {
                Self.identifier(command: command, ticket: $0.id) == identifier
            }
        }
        guard let command = owner else { return false }
        guard !saved.ownership.isResolved(command) else { return true }
        saved.ownership.recordStop(command, until: Date().addingTimeInterval(reminderInterval))
        persist()
        _ = await ensureGuards(command, firstDeadline: Date().addingTimeInterval(reminderInterval))
        return true
    }
}
