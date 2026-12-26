import CoreData
import Foundation
import LoopKit
import Swinject
import Testing

@testable import Trio

@Suite("Quick-Pick Afrezza", .serialized) struct QuickPickAfrezzaTests: Injectable {
    @Injected() var storage: PumpHistoryStorage!
    let coreDataStack: CoreDataStack
    let testContext: NSManagedObjectContext

    init() async throws {
        coreDataStack = try await CoreDataStack.createForTests()
        testContext = coreDataStack.newTaskContext()
        let assemblies: [Assembly] = [StorageAssembly(), ServiceAssembly(), APSAssembly(), TestAssembly(testContext: testContext)]
        injectServices(Assembler(assemblies).resolver)
    }

    @Test("Two 4 U cartridges stay two doses and never become 8 U") func equalCartridgesStaySeparate() {
        let picks = AfrezzaCartridgePicks([.units4, .units4])

        #expect(picks.doses(inhaledAt: Date()).map(\.amount) == [4, 4])
        #expect(picks != AfrezzaCartridgePicks([.units8]))
    }

    @Test("Adding and removing keeps the count per cartridge") func addAndRemove() {
        var picks = AfrezzaCartridgePicks([.units4, .units12, .units4])
        #expect(picks.cartridges == [.units4, .units4, .units12])
        #expect(picks.labelledTotal == 20)

        picks.remove(.units4)
        picks.remove(.units12)
        picks.remove(.units12)
        #expect(picks == AfrezzaCartridgePicks([.units4]))

        picks.remove(.units4)
        #expect(picks.isEmpty)
    }

    @Test("Every dose has its own timestamp and none is in the future") func dosesHaveDistinctTimestamps() {
        let now = Date()
        let timestamps = AfrezzaCartridgePicks([.units4, .units4, .units4, .units12]).doses(inhaledAt: now).map(\.timestamp)

        #expect(Set(timestamps).count == 4)
        #expect(timestamps.max() == now)
    }

    @Test("The breakdown names each cartridge size") func breakdown() {
        let unit = String(localized: "U")
        #expect(
            AfrezzaCartridgePicks([.units12, .units4, .units4])
                .breakdown == "2\u{00A0}×\u{00A0}4\u{00A0}\(unit) + 12\u{00A0}\(unit)"
        )
        #expect(AfrezzaCartridgePicks([.units8]).breakdown == "8\u{00A0}\(unit)")
    }

    @Test("Last logged covers the cartridges logged together, not an earlier dose") func lastLoggedDose() {
        let now = Date()
        let earlier = ExternalInsulinDose(amount: 8, timestamp: now.addingTimeInterval(-60))
        let doses = AfrezzaCartridgePicks([.units4, .units12]).doses(inhaledAt: now)

        let last = Home.StateModel.lastLoggedDose(newestFirst: doses.reversed() + [earlier])

        #expect(last == Home.LoggedAfrezzaDose(labelledDoses: [12, 4], date: now))
        #expect(Home.StateModel.lastLoggedDose(newestFirst: []) == nil)
    }

    @Test("The external cap applies to the counted total, not to the labelled one") func capAppliesToCountedDose() {
        let labelled = AfrezzaCartridgePicks([.units12, .units12]).labelledTotal
        let counted = Treatments.StateModel.countedInsulin(amount: labelled, insulinType: .afrezza)

        #expect(!Home.StateModel.exceedsMaxExternal(afrezzaDose: labelled, maxExternal: counted))
        #expect(Home.StateModel.exceedsMaxExternal(afrezzaDose: labelled, maxExternal: counted - 0.1))
    }

    @Test("Each cartridge is stored and uploaded as its own external Afrezza dose") func storesOneEventPerCartridge() async throws {
        let picks = AfrezzaCartridgePicks([.units4, .units4, .units12])
        #expect(await storage.storeExternalInsulinEvents(picks.doses(inhaledAt: Date()), insulinType: .afrezza))

        let results: Any = try await coreDataStack.fetchEntitiesAsync(
            ofType: PumpEventStored.self, onContext: testContext, predicate: .all, key: "timestamp", ascending: true
        )
        await testContext.perform {
            let events = results as? [PumpEventStored] ?? []
            #expect(events.map { $0.bolus?.amount as? Decimal } == [4, 4, 12])
            #expect(events.allSatisfy { $0.insulinType == InsulinType.afrezza.identifier && $0.bolus?.isExternal == true })
        }

        let uploads = try await storage.getPumpHistoryNotYetUploadedToNightscout()
        #expect(Set(uploads).count == 3)
    }

    @Test("Storing nothing reports that nothing was saved") func storesNothing() async {
        #expect(await storage.storeExternalInsulinEvents([], insulinType: .afrezza) == false)
    }
}
