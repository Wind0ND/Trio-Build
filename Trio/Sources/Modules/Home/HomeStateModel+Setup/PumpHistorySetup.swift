import CoreData
import Foundation

extension Home.StateModel {
    // MARK: - Insulin / Pump History

    @MainActor func setupInsulinController() {
        insulinControllerDelegate.onContentChange = { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.updateInsulinFromController()
                self.displayPumpStatusHighlightMessage()
                self.displayPumpStatusBadge()
            }
        }

        do {
            insulinController.fetchRequest.predicate = .forPump(.pumpHistory(since: chartHistoryStartDate), simulated: glucoseStorage.mockPumpConnected == true)
            try insulinController.performFetch()
            updateInsulinFromController()
        } catch {
            warning(.ui, "Fetching insulin for home screen failed", error: error)
        }
    }

    @MainActor func updateInsulinFromController() {
        guard let objects = insulinController.fetchedObjects else { return }
        insulinFromPersistence = objects

        manualTempBasal = apsManager.isManualTempBasal
        tempBasals = objects.filter { $0.tempBasal != nil }
        suspendAndResumeEvents = objects.filter {
            $0.type == EventType.pumpSuspend.rawValue || $0.type == EventType.pumpResume.rawValue
        }
    }
}
