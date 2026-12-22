import Combine
import CoreData
import Foundation
import SwiftDate
import Swinject

protocol CarbsObserver {
    func carbsDidUpdate(_ carbs: [CarbsEntry])
}

protocol CarbsStorage {
    var updatePublisher: AnyPublisher<Void, Never> { get }
    /// Remote entries' Nightscout `_id`s are recorded for `nightscoutSiteURL`, the site they were fetched from.
    func storeCarbs(_ carbs: [CarbsEntry], areFetchedFromRemote: Bool, nightscoutSiteURL: String?) async throws
    /// Builds a single, real, locally-entered carb entry ready to pass to `storeCarbs`.
    func makeCarbEntry(carbs: Decimal, date: Date) -> CarbsEntry
    /// Swaps a stored meal in one Core Data transaction.
    func replaceCarbs(_ treatmentObjectID: NSManagedObjectID, with entry: CarbsEntry) async throws
    func deleteCarbsEntryStored(_ treatmentObjectID: NSManagedObjectID) async
    func syncDate() -> Date
    func getCarbsForAlgorithm(additionalCarbs: Decimal?, carbsDate: Date?) async throws -> [CarbsEntry]
    func getCarbsNotYetUploadedToNightscout() async throws -> [NightscoutTreatment]
    func getFPUsNotYetUploadedToNightscout() async throws -> [NightscoutTreatment]
    func getCarbsNotYetUploadedToHealth() async throws -> [CarbsEntry]
    func getCarbsNotYetUploadedToTidepool() async throws -> [CarbsEntry]
    /// Resolves a meal root by its own `id` or by the family's `fpuID`, which is the Nightscout `id` of every carb equivalent.
    func fetchMealRoot(handle: UUID) async throws -> (objectID: NSManagedObjectID, snapshot: MealSnapshot)?
}

extension CarbsStorage {
    func storeCarbs(_ carbs: [CarbsEntry], areFetchedFromRemote: Bool) async throws {
        try await storeCarbs(carbs, areFetchedFromRemote: areFetchedFromRemote, nightscoutSiteURL: nil)
    }

    func makeCarbEntry(carbs: Decimal, date: Date, note: String?) -> CarbsEntry {
        let base = makeCarbEntry(carbs: carbs, date: date)
        return CarbsEntry(
            id: base.id,
            createdAt: base.createdAt,
            actualDate: base.actualDate,
            carbs: base.carbs,
            fat: base.fat,
            protein: base.protein,
            note: note,
            enteredBy: base.enteredBy,
            isFPU: base.isFPU,
            fpuID: base.fpuID
        )
    }
}

enum CarbsStorageError: Error, Equatable {
    case ambiguousMealHandle(UUID)
}

final class BaseCarbsStorage: CarbsStorage, Injectable {
    private let processQueue = DispatchQueue(label: "BaseCarbsStorage.processQueue")
    @Injected() private var storage: FileStorage!
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var settings: SettingsManager!

    private let updateSubject = PassthroughSubject<Void, Never>()

    private let settingsProvider = PickerSettingsProvider.shared

    var updatePublisher: AnyPublisher<Void, Never> {
        updateSubject.eraseToAnyPublisher()
    }

    private let makeContext: () -> NSManagedObjectContext

    private let commit: (NSManagedObjectContext) throws -> Void

    init(
        resolver: Resolver,
        commit: @escaping (NSManagedObjectContext) throws -> Void = { try $0.save() },
        contextProvider: (() -> NSManagedObjectContext)? = nil
    ) {
        self.commit = commit
        makeContext = contextProvider ?? { CoreDataStack.shared.newTaskContext() }
        injectServices(resolver)
    }

    func storeCarbs(_ entries: [CarbsEntry], areFetchedFromRemote: Bool, nightscoutSiteURL: String?) async throws {
        var entriesToStore = entries

        if areFetchedFromRemote {
            entriesToStore = try await filterRemoteEntries(entries: entriesToStore, site: nightscoutSiteURL)
        }

        guard !entriesToStore.isEmpty else { return }
        // Each root and its delayed rows form a single meal. Never publish IDs or success
        // until the entire batch has been committed, including the zero-carb roots.
        let meals = entriesToStore.map { ($0, processFPU($0)) }
        let context = makeContext()
        context.name = "storeCarbs"
        let mappings = try await context.perform { () throws -> [(String, String)] in
            var pending: [(String, String)] = []
            do {
                for (entry, equivalents) in meals {
                    let root = self.insertMeal(entry, equivalents: equivalents, into: context, remote: areFetchedFromRemote)
                    if areFetchedFromRemote, let objectID = entry.id {
                        let ids = [root.id?.uuidString, root.fpuID?.uuidString].compactMap { $0 } + equivalents.compactMap(\.id)
                        pending.append(contentsOf: ids.map { ($0, objectID) })
                    }
                }
                try self.commit(context)
                return pending
            } catch {
                context.rollback()
                throw error
            }
        }
        if !mappings.isEmpty { NightscoutObjectIdStore.shared.record(mappings, fromSite: nightscoutSiteURL) }
        updateSubject.send(())
    }

    private func filterRemoteEntries(entries: [CarbsEntry], site: String?) async throws -> [CarbsEntry] {
        let context = makeContext()
        context.name = "filterRemoteEntries"
        // Resolve known remote IDs without passing managed objects between queues.
        guard let existing24hCarbEntries = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.predicateForOneDayAgo,
            key: "date",
            ascending: false,
            batchSize: 50,
            propertiesToFetch: ["date", "id"]
        ) as? [[String: Any]] else {
            throw CoreDataError.fetchError(function: #function, file: #file)
        }

        // Preserve distinct server records sharing a timestamp. For unmapped local rows
        // and old peers without an ID, keep the original conservative timestamp guard.
        let cache = site == nil ? nil : NightscoutObjectIdStore.shared.snapshot()
        let sameSite = cache?.siteURL == NightscoutObjectIdCache.normalizedSiteURL(site)
        var mapped = Set<String>()
        var allDates = Set<Date>()
        var unmappedDates = Set<Date>()
        for row in existing24hCarbEntries {
            guard let date = row["date"] as? Date else { continue }
            allDates.insert(date)
            if sameSite, let local = row["id"] as? UUID, let id = cache?.objectId(forLocalId: local.uuidString) {
                mapped.insert(id.lowercased())
            } else {
                unmappedDates.insert(date)
            }
        }
        return entries.filter { entry in
            let date = entry.actualDate ?? entry.createdAt
            guard let id = NightscoutObjectId(entry.id)?.value else {
                guard allDates.insert(date).inserted else { return false }
                unmappedDates.insert(date)
                return true
            }
            guard !unmappedDates.contains(date), mapped.insert(id).inserted else { return false }
            allDates.insert(date)
            return true
        }
    }

    /**
     Converts fat and protein into delayed carb-equivalent entries (FPU handling).

     Behavior:

     - Calculates carb equivalents from fat and protein
       ((fat × 9 + protein × 4) / 10 × adjustment factor).
     - Rounds down to whole grams.
     - Drops values below 10 g.
     - Caps total equivalents at 99 g.
     - Splits into up to 3 entries.
     - Caps each entry at 33 g.
     - Distributes grams as evenly as possible.

     Timing:

     - First entry is scheduled after the configured delay
       (default: 60 minutes) from the carb entry timestamp.
     - Additional entries are spaced 30 minutes apart.

     Example (default):

     - Carb entry at T
     - 1st equivalent at T + 60 min
     - 2nd equivalent at T + 90 min
     - 3rd equivalent at T + 120 min

     Generated entries:

     - Are marked with `isFPU = true`
     - Contain only carbs (fat and protein set to 0)
     - Share the same `fpuID` as the original carb entry

     - Returns: Scheduled equivalents for this meal only.
     */
    private func processFPU(_ entry: CarbsEntry) -> [CarbsEntry] {
        let fat = entry.fat ?? 0
        let protein = entry.protein ?? 0
        guard fat > 0 || protein > 0 else { return [] }
        let createdAt = entry.createdAt
        let actualDate = entry.actualDate
        let trioSettings = settings.settings
        let providerSettings = settingsProvider.settings

        let adjustment = trioSettings.individualAdjustmentFactor
            .clamp(to: providerSettings.individualAdjustmentFactor)

        let delayMinutes = trioSettings.delay
            .clamp(to: providerSettings.delay)

        let spreadInterval = trioSettings.minuteInterval
            .clamp(to: providerSettings.minuteInterval)

        // Constraints
        let maxTotalGrams = 99
        let maxEntries = 3
        let maxPerEntry = 33
        let minPerEntry = 10
        let spacing = TimeInterval(spreadInterval * 60)

        // kcal -> carb equivalents (kcal/10 * adjustment), rounded down to whole grams
        let kcal = protein * 4 + fat * 9
        let rawEquivalents = Int((kcal / 10) * adjustment)
        let totalGrams = min(maxTotalGrams, max(0, rawEquivalents))

        guard totalGrams >= minPerEntry else {
            return []
        }

        let amounts = splitIntoCarbEquivalents(
            total: totalGrams,
            maxEntries: maxEntries,
            maxPerEntry: maxPerEntry,
            minPerEntry: minPerEntry
        )

        let baseDate = actualDate ?? createdAt
        let start = baseDate.addingTimeInterval(TimeInterval(delayMinutes * 60))
        let fpuID = entry.fpuID.flatMap(UUID.init(uuidString:))?.uuidString ?? UUID().uuidString

        let futureEntries: [CarbsEntry] = amounts.enumerated().map { idx, grams in
            CarbsEntry(
                id: UUID().uuidString,
                createdAt: createdAt,
                actualDate: start.addingTimeInterval(TimeInterval(idx) * spacing),
                carbs: Decimal(grams),
                fat: 0,
                protein: 0,
                note: nil,
                enteredBy: CarbsEntry.local,
                isFPU: true,
                fpuID: fpuID
            )
        }

        return futureEntries
    }

    /**
     Splits a total carb-equivalent value into multiple integer entries.

     - Returns no entries if `total` is below `minPerEntry`.
     - Limits output to `maxEntries`.
     - Caps each entry at `maxPerEntry`.
     - Distributes grams evenly (difference ≤ 1 g).
     - Merges or removes entries below `minPerEntry`.

     - Returns:
       Integer gram values representing the split carb equivalents.
     */
    private func splitIntoCarbEquivalents(
        total: Int,
        maxEntries: Int,
        maxPerEntry: Int,
        minPerEntry: Int
    ) -> [Int] {
        guard total >= minPerEntry else { return [] }

        // Choose an entry count that *guarantees* each entry can be <= maxPerEntry
        let needed = (total + maxPerEntry - 1) / maxPerEntry
        let count = min(maxEntries, max(1, needed))

        // Even split (difference between buckets is at most 1)
        func evenSplit(_ total: Int, count: Int) -> [Int] {
            let base = total / count
            let rem = total % count
            return (0 ..< count).map { base + ($0 < rem ? 1 : 0) }
        }

        var buckets = evenSplit(total, count: count)

        // Enforce minPerEntry by merging any too-small tail bucket into the previous one
        // This should be rare, but it keeps the invariant
        if buckets.count > 1 {
            for i in stride(from: buckets.count - 1, through: 1, by: -1) {
                let v = buckets[i]
                guard v > 0, v < minPerEntry else { continue }
                buckets[i - 1] += v
                buckets[i] = 0
            }
            buckets = buckets.filter { $0 > 0 }
        }

        // Guarantee not to exceed maxPerEntry if merging a reduced count
        // Clamp as final guard here
        buckets = buckets.map { min(maxPerEntry, $0) }.filter { $0 >= minPerEntry }

        return buckets
    }

    @discardableResult private func insertMeal(
        _ entry: CarbsEntry,
        equivalents: [CarbsEntry],
        into context: NSManagedObjectContext,
        remote: Bool
    ) -> CarbEntryStored {
        let newItem = CarbEntryStored(context: context)
        newItem.date = entry.actualDate ?? entry.createdAt
        newItem.carbs = Double(truncating: NSDecimalNumber(decimal: entry.carbs))
        newItem.fat = Double(truncating: NSDecimalNumber(decimal: entry.fat ?? 0))
        newItem.protein = Double(truncating: NSDecimalNumber(decimal: entry.protein ?? 0))
        newItem.note = entry.note
        // Nightscout `_id` values are not UUIDs and are replaced.
        newItem.id = entry.id.flatMap(UUID.init(uuidString:)) ?? UUID()
        newItem.isFPU = false
        newItem.isUploadedToNS = remote
        newItem.isUploadedToHealth = false
        newItem.isUploadedToTidepool = false

        newItem.fpuID = (equivalents.first?.fpuID ?? entry.fpuID).flatMap(UUID.init(uuidString:))
        for equivalent in equivalents {
            let child = CarbEntryStored(context: context)
            child.date = equivalent.actualDate
            child.carbs = Double(truncating: NSDecimalNumber(decimal: equivalent.carbs))
            child.id = equivalent.id.flatMap(UUID.init(uuidString:))
            child.fpuID = newItem.fpuID
            child.isFPU = true
            child.isUploadedToNS = remote
            // Leave Health and Tidepool flags unset for delayed equivalents.
        }
        return newItem
    }

    /// Replaces a stored meal, together with any carb equivalents sharing its `fpuID`.
    ///
    /// The deletes and the inserts go through the same context and are committed by a single `save()`.
    /// A failure therefore leaves the old meal in place rather than deleting it without a replacement.
    func replaceCarbs(_ treatmentObjectID: NSManagedObjectID, with entry: CarbsEntry) async throws {
        let carbEquivalents = processFPU(entry)

        let context = makeContext()
        context.name = "replaceCarbs"
        context.transactionAuthor = "replaceCarbs"

        try await context.perform {
            // A fetch reads the store, so rows removed by a batch delete are not served from the row cache.
            let rootRequest: NSFetchRequest<CarbEntryStored> = CarbEntryStored.fetchRequest()
            rootRequest.predicate = NSPredicate(format: "SELF == %@", treatmentObjectID)
            rootRequest.fetchLimit = 1

            guard let storedEntry = try context.fetch(rootRequest).first else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            // Deleted through the context instead of an NSBatchDeleteRequest, which would commit on its own.
            if let fpuID = storedEntry.fpuID {
                let familyRequest: NSFetchRequest<CarbEntryStored> = CarbEntryStored.fetchRequest()
                familyRequest.predicate = NSPredicate(format: "fpuID == %@", fpuID as CVarArg)
                for entryToDelete in try context.fetch(familyRequest) {
                    context.delete(entryToDelete)
                }
            } else {
                context.delete(storedEntry)
            }

            self.insertMeal(entry, equivalents: carbEquivalents, into: context, remote: false)
            do {
                try self.commit(context)
            } catch {
                context.rollback()
                throw error
            }
        }

        updateSubject.send(())
    }

    func syncDate() -> Date {
        Date().addingTimeInterval(-1.days.timeInterval)
    }

    /// Fetches the last day of carbs and converts them into the `CarbsEntry` values the oref algorithm
    /// consumes, optionally appending a synthetic "additional carbs" entry for bolus simulation.
    func getCarbsForAlgorithm(additionalCarbs: Decimal? = nil, carbsDate: Date? = nil) async throws -> [CarbsEntry] {
        let context = makeContext()
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.predicateForOneDayAgo,
            key: "date",
            ascending: false
        )

        return try await context.perform {
            guard let carbResults = results as? [CarbEntryStored] else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            var entries = carbResults.map { Self.mapToCarbsEntry($0) }

            if let additionalCarbs = additionalCarbs {
                entries.append(Self.additionalCarbsEntry(carbs: additionalCarbs, date: carbsDate ?? Date()))
            }

            return entries
        }
    }

    /// Converts CoreData stored carb entries into a struct that the oref algorithm can use
    static func mapToCarbsEntry(_ carbEntry: CarbEntryStored) -> CarbsEntry {
        // The old encode used `date ?? Date()` for both created_at and actualDate.
        let date = carbEntry.date ?? Date()
        return CarbsEntry(
            id: carbEntry.id?.uuidString,
            createdAt: date,
            actualDate: date,
            carbs: Decimal(algorithmValue: carbEntry.carbs),
            fat: Decimal(algorithmValue: carbEntry.fat),
            protein: Decimal(algorithmValue: carbEntry.protein),
            note: nil,
            enteredBy: CarbsEntry.local,
            isFPU: carbEntry.isFPU,
            fpuID: nil
        )
    }

    /// Builds the synthetic "additional carbs" entry that the determine-basal flow appends for bolus
    /// simulation.
    static func additionalCarbsEntry(carbs: Decimal, date: Date, id: String = UUID().uuidString) -> CarbsEntry {
        CarbsEntry(
            id: id,
            createdAt: date,
            actualDate: date,
            carbs: carbs,
            fat: 0,
            protein: 0,
            note: nil,
            enteredBy: CarbsEntry.local,
            isFPU: false,
            fpuID: nil
        )
    }

    /// Builds a single, real, locally-entered carb entry ready to pass to `storeCarbs`. Kept separate from
    /// `additionalCarbsEntry`, which is for the determine-basal flow's synthetic bolus-simulation input.
    func makeCarbEntry(carbs: Decimal, date: Date) -> CarbsEntry {
        CarbsEntry(
            id: UUID().uuidString,
            createdAt: date,
            actualDate: date,
            carbs: carbs,
            fat: 0,
            protein: 0,
            note: nil,
            enteredBy: CarbsEntry.local,
            isFPU: false,
            fpuID: nil
        )
    }

    func deleteCarbsEntryStored(_ treatmentObjectID: NSManagedObjectID) async {
        let context = makeContext()
        context.name = "deleteCarbsEntryStored"

        var carbEntryFromCoreData: CarbEntryStored?

        await context.perform {
            do {
                carbEntryFromCoreData = try context.existingObject(with: treatmentObjectID) as? CarbEntryStored
                guard let carbEntry = carbEntryFromCoreData else {
                    warning(.storage, "Carb entry to delete not found")
                    return
                }

                // entry has fpuID
                // case 1: carb equivalent entry
                // case 2: "parent" entry, but containing fat and/or protein, and possibly carbs
                // => use fpuID ID to delete all corresponding entries via batch delete
                if let fpuID = carbEntry.fpuID {
                    // fetch request for all carb entries with the same id
                    let fetchRequest: NSFetchRequest<NSFetchRequestResult> = CarbEntryStored.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "fpuID == %@", fpuID as CVarArg)

                    // NSBatchDeleteRequest
                    let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
                    deleteRequest.resultType = .resultTypeCount

                    // execute the batch delete request
                    let result = try context.execute(deleteRequest) as? NSBatchDeleteResult
                    debug(.storage, "Deleted \(result?.result ?? 0) carb entries with FPU ID \(fpuID)")

                    // Notifiy subscribers of the batch delete
                    self.updateSubject.send(())
                }
                // entry has no fpuID
                // => it's a carb-only entry. use its ID to for deletion
                else {
                    context.delete(carbEntry)

                    guard context.hasChanges else { return }
                    try context.save()

                    debug(.storage, "Deleted carb entry")
                }

            } catch {
                warning(.storage, "Deleting carb entry failed", error: error)
            }
        }
    }

    func fetchMealRoot(handle: UUID) async throws -> (objectID: NSManagedObjectID, snapshot: MealSnapshot)? {
        let context = makeContext()
        context.name = "fetchMealRoot"

        return try await context.perform {
            let request: NSFetchRequest<CarbEntryStored> = CarbEntryStored.fetchRequest()
            request.predicate = NSPredicate(
                format: "(id == %@ OR fpuID == %@) AND isFPU == NO",
                handle as CVarArg,
                handle as CVarArg
            )
            request.fetchLimit = 2

            let rows = try context.fetch(request)
            guard let row = rows.first else { return nil }
            guard rows.count == 1 else { throw CarbsStorageError.ambiguousMealHandle(handle) }
            guard let id = row.id, let date = row.date else { return nil }
            return (
                row.objectID,
                MealSnapshot(
                    id: id,
                    fpuID: row.fpuID,
                    date: date,
                    carbs: Decimal(row.carbs),
                    fat: Decimal(row.fat),
                    protein: Decimal(row.protein),
                    note: row.note
                )
            )
        }
    }

    func getCarbsNotYetUploadedToNightscout() async throws -> [NightscoutTreatment] {
        let context = makeContext()
        context.name = "getCarbsNotYetUploadedToNightscout"
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.carbsNotYetUploadedToNightscout,
            key: "date",
            ascending: false
        )

        return try await context.perform {
            guard let carbEntries = results as? [CarbEntryStored] else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            return carbEntries.map { result in
                NightscoutTreatment(
                    duration: nil,
                    rawDuration: nil,
                    rawRate: nil,
                    absolute: nil,
                    rate: nil,
                    eventType: .nsCarbCorrection,
                    createdAt: result.date,
                    enteredBy: CarbsEntry.local,
                    bolus: nil,
                    insulin: nil,
                    notes: result.note,
                    carbs: Decimal(result.carbs),
                    fat: Decimal(result.fat),
                    protein: Decimal(result.protein),
                    foodType: result.note,
                    targetTop: nil,
                    targetBottom: nil,
                    id: result.id?.uuidString,
                    fpuID: result.fpuID?.uuidString
                )
            }
        }
    }

    func getFPUsNotYetUploadedToNightscout() async throws -> [NightscoutTreatment] {
        let context = makeContext()
        context.name = "getFPUsNotYetUploadedToNightscout"
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.fpusNotYetUploadedToNightscout,
            key: "date",
            ascending: false
        )

        return try await context.perform {
            guard let fpuEntries = results as? [CarbEntryStored] else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            return fpuEntries.map { result in
                NightscoutTreatment(
                    duration: nil,
                    rawDuration: nil,
                    rawRate: nil,
                    absolute: nil,
                    rate: nil,
                    eventType: .nsCarbCorrection,
                    createdAt: result.date,
                    enteredBy: CarbsEntry.local,
                    bolus: nil,
                    insulin: nil,
                    notes: result.note,
                    carbs: Decimal(result.carbs),
                    fat: Decimal(result.fat),
                    protein: Decimal(result.protein),
                    foodType: result.note,
                    targetTop: nil,
                    targetBottom: nil,
                    id: result.fpuID?.uuidString,
                    fpuID: result.fpuID?.uuidString
                )
            }
        }
    }

    func getCarbsNotYetUploadedToHealth() async throws -> [CarbsEntry] {
        let context = makeContext()
        context.name = "getCarbsNotYetUploadedToHealth"
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.carbsNotYetUploadedToHealth,
            key: "date",
            ascending: false
        )

        return try await context.perform {
            guard let carbEntries = results as? [CarbEntryStored] else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            return carbEntries.map { result in
                CarbsEntry(
                    id: result.id?.uuidString,
                    createdAt: result.date ?? Date(),
                    actualDate: result.date,
                    carbs: Decimal(result.carbs),
                    fat: Decimal(result.fat),
                    protein: Decimal(result.protein),
                    note: result.note,
                    enteredBy: CarbsEntry.local,
                    isFPU: result.isFPU,
                    fpuID: result.fpuID?.uuidString
                )
            }
        }
    }

    func getCarbsNotYetUploadedToTidepool() async throws -> [CarbsEntry] {
        let context = makeContext()
        context.name = "getCarbsNotYetUploadedToTidepool"
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: CarbEntryStored.self,
            onContext: context,
            predicate: NSPredicate.carbsNotYetUploadedToTidepool,
            key: "date",
            ascending: false
        )

        return try await context.perform {
            guard let carbEntries = results as? [CarbEntryStored] else {
                throw CoreDataError.fetchError(function: #function, file: #file)
            }

            return carbEntries.map { result in
                CarbsEntry(
                    id: result.id?.uuidString,
                    createdAt: result.date ?? Date(),
                    actualDate: result.date,
                    carbs: Decimal(result.carbs),
                    fat: nil,
                    protein: nil,
                    note: result.note,
                    enteredBy: CarbsEntry.local,
                    isFPU: nil,
                    fpuID: nil
                )
            }
        }
    }
}
