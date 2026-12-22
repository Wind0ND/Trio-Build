import CoreData
import Foundation
import Testing

@testable import Trio

@Suite("Hiro profile schema migration") struct HiroProfileMigrationTests {
    @Test("Historical stores migrate without losing glucose provenance", arguments: [
        "TrioCoreDataPersistentContainer",
        "TrioCoreDataPersistentContainerV2",
        "TrioCoreDataPersistentContainerUpstream110"
    ]) func migratesHistoricalStore(version: String) throws {
        let bundle = Bundle(for: CoreDataStack.self)
        let directory = try #require(bundle.url(forResource: "TrioCoreDataPersistentContainer", withExtension: "momd"))
        let oldModel = try #require(NSManagedObjectModel(contentsOf: directory.appendingPathComponent(version + ".mom")))
        let newModel = CoreDataStack.managedObjectModel
        for name in ["TherapyProfileStored", "TherapyProfileEntryStored", "ScheduledProfileSwitchStored", "TherapyProfileSwitchStored"] {
            #expect(newModel.entitiesByName[name] != nil)
        }
        let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: temporary) }
        let url = temporary.appendingPathComponent("migration.sqlite")
        let id = UUID()
        let oldCoordinator = NSPersistentStoreCoordinator(managedObjectModel: oldModel)
        let oldStore = try oldCoordinator.addPersistentStore(type: .sqlite, at: url)
        let oldContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        oldContext.persistentStoreCoordinator = oldCoordinator
        try oldContext.performAndWait {
            let sample = NSEntityDescription.insertNewObject(forEntityName: "GlucoseStored", into: oldContext)
            sample.setValue(id, forKey: "id")
            sample.setValue(Date(timeIntervalSince1970: 1_800_000_000), forKey: "date")
            sample.setValue(123, forKey: "glucose")
            if sample.entity.attributesByName["isSimulated"] != nil {
                sample.setValue(true, forKey: "isSimulated")
                sample.setValue(2, forKey: "noise")
            }
            if oldModel.entitiesByName["TherapyProfileStored"] != nil {
                let profile = NSEntityDescription.insertNewObject(forEntityName: "TherapyProfileStored", into: oldContext)
                profile.setValue("Upstream Default", forKey: "name")
                profile.setValue(true, forKey: "isActive")
            }
            try oldContext.save()
            oldContext.reset()
        }
        try oldCoordinator.remove(oldStore)
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: newModel)
        let store = try coordinator.addPersistentStore(type: .sqlite, at: url, options: [
            NSMigratePersistentStoresAutomaticallyOption: true,
            NSInferMappingModelAutomaticallyOption: true
        ])
        defer { try? coordinator.remove(store) }
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        try context.performAndWait {
            let request = NSFetchRequest<NSManagedObject>(entityName: "GlucoseStored")
            let rows = try context.fetch(request)
            let row = try #require(rows.first)
            #expect(rows.count == 1)
            #expect(row.value(forKey: "id") as? UUID == id)
            #expect((row.value(forKey: "glucose") as? NSNumber)?.intValue == 123)
            if version.hasSuffix("V2") {
                #expect((row.value(forKey: "isSimulated") as? NSNumber)?.boolValue == true)
                #expect((row.value(forKey: "noise") as? NSNumber)?.intValue == 2)
            }
            if version.hasSuffix("Upstream110") {
                #expect(row.value(forKey: "isSimulated") == nil)
                let profileReq = NSFetchRequest<NSManagedObject>(entityName: "TherapyProfileStored")
                let profiles = try context.fetch(profileReq)
                #expect(profiles.count == 1)
                #expect(profiles.first?.value(forKey: "name") as? String == "Upstream Default")
            }
        }
    }
}
