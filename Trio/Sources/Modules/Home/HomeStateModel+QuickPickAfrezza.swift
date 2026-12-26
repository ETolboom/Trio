import CoreData
import Foundation
import LoopKit

/// The cartridge strengths Afrezza comes in: 4 U blue, 8 U green and 12 U yellow
/// (FDA prescribing information, section 3).
enum AfrezzaCartridge: Int, CaseIterable, Identifiable {
    case units4 = 4
    case units8 = 8
    case units12 = 12

    var id: Int { rawValue }
    /// Labelled units, not subcutaneous units
    var units: Decimal { Decimal(rawValue) }
}

/// The cartridges picked on the Afrezza card. How long Afrezza acts depends on the labelled dose, so two 4 U
/// cartridges are not one 8 U cartridge: every cartridge is stored as its own dose and never summed into one.
struct AfrezzaCartridgePicks: Equatable {
    private var counts: [AfrezzaCartridge: Int] = [:]

    init(_ cartridges: [AfrezzaCartridge] = []) {
        cartridges.forEach { add($0) }
    }

    var isEmpty: Bool { counts.isEmpty }
    /// One element per cartridge, smallest first
    var cartridges: [AfrezzaCartridge] {
        AfrezzaCartridge.allCases.flatMap { Array(repeating: $0, count: count(of: $0)) }
    }

    /// For the external insulin cap and the counted total only, never to store as one dose
    var labelledTotal: Decimal { cartridges.reduce(0) { $0 + $1.units } }

    func count(of cartridge: AfrezzaCartridge) -> Int { counts[cartridge] ?? 0 }

    mutating func add(_ cartridge: AfrezzaCartridge) { counts[cartridge, default: 0] += 1 }

    mutating func remove(_ cartridge: AfrezzaCartridge) {
        let remaining = count(of: cartridge) - 1
        counts[cartridge] = remaining > 0 ? remaining : nil
    }

    /// One dose per cartridge, one second apart and none in the future. Nightscout treatments with the same
    /// timestamp count as the same treatment, so equal cartridges must not share one.
    func doses(inhaledAt date: Date) -> [ExternalInsulinDose] {
        let cartridges = cartridges
        return cartridges.enumerated().map { index, cartridge in
            ExternalInsulinDose(
                amount: cartridge.units,
                timestamp: date.addingTimeInterval(-TimeInterval(cartridges.count - 1 - index))
            )
        }
    }

    /// For example "2 × 4 U + 12 U", with non-breaking spaces so a line never ends between a number and its unit
    static func breakdown(of labelledDoses: [Decimal]) -> String {
        let counts = Dictionary(grouping: labelledDoses, by: { $0 }).mapValues(\.count)
        return counts.sorted { $0.key < $1.key }.map { dose, count in
            let amount = "\(dose.formatted(.insulin))\u{00A0}" +
                String(localized: "U", comment: "Insulin unit abbreviation shown next to a quick-pick bolus amount")
            return count > 1 ? "\(count)\u{00A0}×\u{00A0}\(amount)" : amount
        }.joined(separator: " + ")
    }

    var breakdown: String { Self.breakdown(of: cartridges.map(\.units)) }
}

extension Home.StateModel {
    /// Pages of the quick-pick gallery, in swipe order. The order is fixed, so the long press always opens on the same card.
    var quickPickCards: [Home.QuickPickCard] {
        var cards: [Home.QuickPickCard] = []
        if enableQuickPickTreatments { cards.append(.treatments) }
        if enableQuickPickAfrezza { cards.append(.afrezza) }
        return cards
    }

    /// Same cap as the Treatments screen applies to external insulin
    var maxExternalInsulin: Decimal { settingsManager.pumpSettings.maxBolus * 3 }

    static func exceedsMaxExternal(afrezzaDose: Decimal, maxExternal: Decimal) -> Bool {
        Treatments.StateModel.countedInsulin(amount: afrezzaDose, insulinType: .afrezza) > maxExternal
    }

    func loadLastAfrezzaDose() async {
        guard enableQuickPickAfrezza else { return }

        let context = CoreDataStack.shared.newTaskContext()
        let cutoff = Date().addingTimeInterval(-24 * 60 * 60)
        var lastDose: Home.LoggedAfrezzaDose?
        do {
            let results: Any = try await CoreDataStack.shared.fetchEntitiesAsync(
                ofType: PumpEventStored.self,
                onContext: context,
                predicate: NSPredicate(
                    format: "insulinType == %@ AND bolus.isExternal == true AND timestamp >= %@",
                    InsulinType.afrezza.identifier,
                    cutoff as NSDate
                ),
                key: "timestamp",
                ascending: false
            )
            lastDose = await context.perform {
                let doses = (results as? [PumpEventStored] ?? []).compactMap { event -> ExternalInsulinDose? in
                    guard let date = event.timestamp, let amount = event.bolus?.amount else { return nil }
                    return ExternalInsulinDose(amount: amount as Decimal, timestamp: date)
                }
                return Self.lastLoggedDose(newestFirst: doses)
            }
        } catch {
            warning(.ui, "Fetching the last Afrezza dose failed", error: error)
        }

        let loadedDose = lastDose
        await MainActor.run { lastAfrezzaDose = loadedDose }
    }

    /// Collects the newest dose and the ones logged with it, which are a second apart
    static func lastLoggedDose(newestFirst doses: [ExternalInsulinDose]) -> Home.LoggedAfrezzaDose? {
        guard let newest = doses.first else { return nil }
        var together = [newest]
        for dose in doses.dropFirst() {
            guard together[together.count - 1].timestamp.timeIntervalSince(dose.timestamp) < 2 else { break }
            together.append(dose)
        }
        return Home.LoggedAfrezzaDose(labelledDoses: together.map(\.amount), date: newest.timestamp)
    }

    /// Logs the inhaled cartridges as external insulin, one dose each. Nothing here reaches the pump, and the
    /// cartridges are stored as picked or not at all: they are never reduced to fit a limit.
    func logQuickPickAfrezza(_ picks: AfrezzaCartridgePicks) async -> Home.QuickPickAfrezzaOutcome {
        guard !picks.isEmpty,
              !Self.exceedsMaxExternal(afrezzaDose: picks.labelledTotal, maxExternal: maxExternalInsulin)
        else {
            warning(.treatments, "Quick pick Afrezza of \(picks.breakdown) rejected")
            return .rejected
        }

        let inhaledAt = Date()
        do {
            guard try await unlockmanager.unlock() else { return .notAuthenticated }
        } catch {
            warning(.treatments, "Authentication for quick pick Afrezza failed", error: error)
            return .notAuthenticated
        }

        guard await pumpHistoryStorage.storeExternalInsulinEvents(
            picks.doses(inhaledAt: inhaledAt),
            insulinType: .afrezza
        ) else {
            return .notSaved
        }
        info(.treatments, "Quick pick Afrezza of \(picks.breakdown) logged")

        // The dose is stored from here on. A failed determination must not read as "not logged",
        // or the user would log the same dose twice; the next loop picks it up.
        do {
            try await apsManager.determineBasalSync()
        } catch {
            warning(.treatments, "Determination after quick pick Afrezza failed", error: error)
        }
        return .logged
    }
}
