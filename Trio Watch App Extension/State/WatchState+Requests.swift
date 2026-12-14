import Foundation
import WatchConnectivity

// MARK: - Send Data to Phone

extension WatchState {
    /// Sends the entry confirmed with the crown: its carbs, if any, then the bolus.
    /// Refuses an entry older than `entryLifetime` and clears it instead.
    func sendConfirmedEntry(bolusAmount amount: Decimal, confirmedCarbs carbs: Int, at now: Date = Date()) {
        guard pendingReceipt == nil, refuseIfExpired(at: now) == false else { return }
        guard bolusAmount == amount, carbsAmount == carbs else {
            clearEntry()
            handleRequestNotSent(Self.entryExpiredMessage)
            return
        }

        clearEntry()
        // Existing phones support this transaction. The meal must save before the phone
        // can request the bolus. Confirming an override later never resends the meal.
        sendBolusRequest(amount, carbs: carbs, at: now)
    }

    /// Sends a carbs-only entry ("Log Carbs"). Refuses an entry older than `entryLifetime` and clears it instead.
    func sendCarbsEntry(_ amount: Int, at now: Date = Date()) {
        guard pendingReceipt == nil, refuseIfExpired(at: now) == false else { return }

        clearEntry()
        sendCarbsRequest(amount, now)
    }

    private func refuseIfExpired(at now: Date) -> Bool {
        guard !isEntryFresh(at: now) else { return false }
        WatchLogger.shared.warning(.treatments, "Entry older than \(Int(Self.entryLifetime / 60)) min not sent")
        clearEntry()
        handleRequestNotSent(Self.entryExpiredMessage)
        return true
    }

    /// Sends a bolus insulin request to the paired iPhone
    /// - Parameters:
    ///   - amount: The insulin amount to be delivered
    ///   - pendingOverride: The phone's request to confirm past failed safety checks, if the user just confirmed it
    func sendBolusRequest(
        _ amount: Decimal, confirming pendingOverride: PendingBolusOverride? = nil, carbs: Int = 0, at now: Date = Date()
    ) {
        guard pendingReceipt == nil else { return }
        pendingBolusOverride = nil
        guard isAllowedByUsageMode(\.allowsTreatments, .bolus, action: "Bolus") else { return }

        guard WatchBolusSteps.valid(amount, step: bolusIncrement, limit: maxBolus),
              let wire = WatchBolusSteps.wireValue(amount),
              carbs == 0 || WatchBolusSteps.permitsCarbs(Decimal(carbs), limit: maxCarbs)
        else {
            WatchLogger.shared.warning(.bolus, "Bolus of \(amount) U not sent, invalid amount or settings")
            handleRequestNotSent(amount <= 0 ? Self.invalidBolusAmountMessage :
                String(localized: "Check device settings, connect to phone, and try again."))
            return
        }

        guard let session = reachableSession(.bolus, notSentLog: "Bolus request not sent, phone unreachable") else { return }

        var message: [String: Any] = [WatchMessageKeys.bolus: wire]
        if carbs > 0 {
            message[WatchMessageKeys.carbs] = carbs
            message[WatchMessageKeys.date] = now.timeIntervalSince1970
        }
        if let pendingOverride {
            WatchLogger.shared.info(
                .bolus,
                "Bolus of \(amount) U requested, confirmed past \(pendingOverride.overriddenChecks)"
            )
            message[WatchMessageKeys.overriddenBolusChecks] = pendingOverride.overriddenChecks
            message[WatchMessageKeys.bolusOverrideIssuedAt] = pendingOverride.issuedAt
        } else {
            WatchLogger.shared.info(.bolus, "Bolus of \(amount) U requested")
        }

        send(message, on: session, .bolus, failureLog: "Sending bolus request failed")
    }

    /// Sends a carbohydrate entry request to the paired iPhone
    /// - Parameters:
    ///   - amount: The amount of carbs in grams
    ///   - date: The timestamp for the carb entry (defaults to current time)
    func sendCarbsRequest(_ amount: Int, _ date: Date = Date()) {
        guard pendingReceipt == nil else { return }
        guard WatchBolusSteps.permitsCarbs(Decimal(amount), limit: maxCarbs) else {
            handleRequestNotSent(String(localized: "Check device settings, connect to phone, and try again."))
            return
        }
        guard isAllowedByUsageMode(\.allowsTreatments, .treatments, action: "Carbs") else { return }
        guard let session = reachableSession(.treatments, notSentLog: "Carbs request not sent, phone unreachable") else { return }

        WatchLogger.shared.info(.treatments, "Carbs of \(amount) g requested for \(date)")

        let message: [String: Any] = [
            WatchMessageKeys.carbs: amount,
            WatchMessageKeys.date: date.timeIntervalSince1970
        ]
        send(message, on: session, .treatments, failureLog: "Sending carbs request failed")
    }

    /// Sends a request to cancel the current override preset to the paired iPhone
    func sendCancelOverrideRequest() {
        guard isAllowedByUsageMode(\.allowsAdjustments, .treatments, action: "Override cancel") else { return }
        guard let session = reachableSession(.treatments, notSentLog: "Override cancel not sent, phone unreachable")
        else { return }

        WatchLogger.shared.info(.treatments, "Override cancel requested")

        send([WatchMessageKeys.cancelOverride: true], on: session, .treatments, failureLog: "Sending override cancel failed")
    }

    /// Sends a request to activate an override preset to the paired iPhone
    /// - Parameter presetName: The name of the override preset to activate
    func sendActivateOverrideRequest(presetName: String) {
        guard isAllowedByUsageMode(\.allowsAdjustments, .treatments, action: "Override") else { return }
        guard let session = reachableSession(.treatments, notSentLog: "Override request not sent, phone unreachable")
        else { return }

        WatchLogger.shared.info(.treatments, "Override preset \(presetName) requested")

        send(
            [WatchMessageKeys.activateOverride: presetName],
            on: session,
            .treatments,
            failureLog: "Sending override request failed"
        )
    }

    /// Sends a request to cancel the current temporary target to the paired iPhone
    func sendCancelTempTargetRequest() {
        guard isAllowedByUsageMode(\.allowsAdjustments, .treatments, action: "Temp target cancel") else { return }
        guard let session = reachableSession(.treatments, notSentLog: "Temp target cancel not sent, phone unreachable")
        else { return }

        WatchLogger.shared.info(.treatments, "Temp target cancel requested")

        send(
            [WatchMessageKeys.cancelTempTarget: true],
            on: session,
            .treatments,
            failureLog: "Sending temp target cancel failed"
        )
    }

    /// Sends a request to activate a temporary target preset to the paired iPhone
    /// - Parameter presetName: The name of the temporary target preset to activate
    func sendActivateTempTargetRequest(presetName: String) {
        guard isAllowedByUsageMode(\.allowsAdjustments, .treatments, action: "Temp target") else { return }
        guard let session = reachableSession(.treatments, notSentLog: "Temp target request not sent, phone unreachable")
        else { return }

        WatchLogger.shared.info(.treatments, "Temp target preset \(presetName) requested")

        send(
            [WatchMessageKeys.activateTempTarget: presetName],
            on: session,
            .treatments,
            failureLog: "Sending temp target request failed"
        )
    }

    /// Refuses a request the phone's Watch Usage Mode does not allow, before anything is sent
    private func isAllowedByUsageMode(
        _ permission: KeyPath<WatchUsageMode, Bool>,
        _ category: WatchLogEntry.Category,
        action: String
    ) -> Bool {
        guard watchUsageMode[keyPath: permission] else {
            WatchLogger.shared.warning(category, "\(action) not sent, not allowed in watch usage mode \(watchUsageMode.rawValue)")
            handleRequestNotSent(WatchUsageMode.notAllowedMessage)
            return false
        }
        return true
    }

    /// The session when the phone can take a request; otherwise tells the user nothing was sent
    private func reachableSession(_ category: WatchLogEntry.Category, notSentLog: String) -> WCSession? {
        guard let session = session, session.isReachable else {
            WatchLogger.shared.warning(category, notSentLog)
            handleRequestNotSent(Self.phoneUnreachableMessage)
            return nil
        }
        return session
    }

    /// Sends a treatment request and waits for the phone's acknowledgment
    private func send(
        _ message: [String: Any],
        on session: WCSession,
        _ category: WatchLogEntry.Category,
        failureLog: String
    ) {
        guard pendingReceipt == nil else { return }
        let receipt = WatchRequestReceipt(message: message, requiresID: phoneSupportsRequestIDs)
        guard phoneSupportsRequestIDs || !ambiguousLegacyReplies.contains(receipt.expected) else {
            handleRequestNotSent(Self.noAnswerMessage)
            return
        }
        var outbound = message
        outbound[WatchMessageKeys.requestID] = receipt.id
        beginAwaitingAcknowledgment(receipt: receipt)

        session.sendMessage(outbound, replyHandler: nil) { error in
            WatchLogger.shared.error(category, failureLog, error: error)
            DispatchQueue.main.async {
                guard self.pendingReceipt?.id == receipt.id else { return }
                self.handleMissingAcknowledgment()
            }
        }
    }

    func cancelRecommendation() {
        if recommendationRequest?.requiresID == false {
            // An old phone cannot distinguish this late answer from a subsequent draft.
            ambiguousLegacyRecommendation = true
        }
        recommendationRequest = nil
        showBolusCalculationProgress = false
    }

    func applyRecommendation(_ value: Decimal, reply: String?, uptime: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        guard let request = recommendationRequest, value.isFinite, value >= 0,
              request.accepts(reply: reply, carbs: carbsAmount, uptime: uptime)
        else { return }
        recommendationRequest = nil
        showBolusCalculationProgress = false
        recommendedBolus = value
    }

    func requestBolusRecommendation() {
        cancelRecommendation()
        recommendedBolus = 0
        guard let session, session.isReachable else { return }

        let request = WatchRecommendationRequest(
            carbs: carbsAmount, requiresID: phoneSupportsRequestIDs || ambiguousLegacyRecommendation,
            deadline: ProcessInfo.processInfo.systemUptime + 3
        )
        recommendationRequest = request
        showBolusCalculationProgress = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            guard self.recommendationRequest?.id == request.id else { return }
            self.cancelRecommendation()
        }

        session.sendMessage([
            WatchMessageKeys.requestBolusRecommendation: true,
            WatchMessageKeys.requestID: request.id,
            WatchMessageKeys.carbs: carbsAmount
        ], replyHandler: nil) { error in
            WatchLogger.shared.warning(.bolus, "Requesting bolus recommendation failed", error: error)
            DispatchQueue.main.async {
                guard self.recommendationRequest?.id == request.id else { return }
                self.cancelRecommendation()
            }
        }
    }

    /// - Returns: `true` if the request was sent.
    @discardableResult func requestWatchStateUpdate() -> Bool {
        guard let session = session else {
            WatchLogger.shared.warning(.connectivity, "No session for a state update")
            return false
        }

        guard session.activationState == .activated else {
            WatchLogger.shared.debug(.connectivity, "Session not activated, activating")
            session.activate()
            return false
        }

        if session.isReachable {
            WatchLogger.shared.debug(.data, "Requesting a state update from the phone")

            let message = [WatchMessageKeys.requestWatchUpdate: WatchMessageKeys.watchState]

            session.sendMessage(message, replyHandler: { reply in
                DispatchQueue.main.async {
                    // Empty reply: the phone had no state.
                    let accepted = !reply.isEmpty && self.acceptWatchStatePayload(reply)
                    self.endSync(hidingAnimation: !accepted)
                }
            }, errorHandler: { error in
                WatchLogger.shared.warning(.connectivity, "Requesting a state update failed", error: error)
                DispatchQueue.main.async {
                    self.endSync(hidingAnimation: true)
                }
            })
            return true
        } else {
            WatchLogger.shared.debug(.connectivity, "Phone unreachable, state update not requested")
            return false
        }
    }

    /// Snoozes all alarms on the iPhone for the given duration. A duration of 0 ends the snooze.
    func sendSnoozeRequest(minutes: Int) {
        WatchLogger.shared.debug(.connectivity, "Sending snooze request: \(minutes) min")

        snoozeUntilDate = minutes > 0 ? Date().addingTimeInterval(TimeInterval(minutes * 60)) : .distantPast
        WatchNotificationHandler.shared.sendSnoozeRequest(minutes: minutes)
    }
}
