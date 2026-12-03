import SwiftUI

/// One rendered candidate.
///
/// `id` must match a `GalleryRegistry.candidates` entry: the inventory holds the
/// metadata (sources, API sketch, port manifest), this holds the view. The tier
/// is repeated here because a candidate can be rendered from more than one
/// source at different tiers; the specimen states which one it actually shows.
@MainActor struct GallerySpecimen {
    let id: String
    let tier: GalleryTier
    let makeView: () -> AnyView

    init(id: String, tier: GalleryTier, @ViewBuilder view: @escaping () -> some View) {
        self.id = id
        self.tier = tier
        makeView = { AnyView(view()) }
    }
}

extension GalleryRegistry {
    /// The specimens that exist so far, in inventory order. A candidate without
    /// an entry here is inventoried but not yet rendered.
    @MainActor static let specimens: [GallerySpecimen] = [
        GallerySpecimen(id: "lifecycle-bar", tier: .a) {
            LifecycleBarSpecimen()
        },
        GallerySpecimen(id: "status-row", tier: .b) {
            StatusRowSpecimen()
        },
        GallerySpecimen(id: "status-display", tier: .a) {
            StatusDisplaySpecimen()
        },
        GallerySpecimen(id: "error-summary", tier: .a) {
            ErrorSummarySpecimen()
        },
        GallerySpecimen(id: "account-login", tier: .b) {
            AccountLoginSpecimen()
        },
        GallerySpecimen(id: "scanner-discovery", tier: .b) {
            ScannerDiscoverySpecimen()
        },
        GallerySpecimen(id: "scanner-pairing", tier: .b) {
            ScannerPairingSpecimen()
        },
        GallerySpecimen(id: "guide-carousel", tier: .b) {
            GuideCarouselSpecimen()
        },
        GallerySpecimen(id: "callout", tier: .b) {
            CalloutSpecimen()
        },
        GallerySpecimen(id: "setup-complete", tier: .a) {
            SetupCompleteSpecimen()
        },
        GallerySpecimen(id: "action-cards", tier: .b) {
            ActionCardsSpecimen()
        },
        GallerySpecimen(id: "choice-list", tier: .a) {
            ChoiceListSpecimen()
        },
        GallerySpecimen(id: "temp-basal", tier: .a) {
            TempBasalSpecimen()
        },
        GallerySpecimen(id: "insulin-type", tier: .a) {
            InsulinTypeSpecimen()
        },
        GallerySpecimen(id: "reservoir", tier: .a) {
            ReservoirSpecimen()
        },
        GallerySpecimen(id: "card", tier: .a) {
            CardSpecimen()
        },
        GallerySpecimen(id: "calibration-flow", tier: .b) {
            CalibrationFlowSpecimen()
        },
        GallerySpecimen(id: "composite-device-status-section", tier: .b) {
            SensorStatusSectionSpecimen()
        },
        GallerySpecimen(id: "composite-pump-manage-section", tier: .b) {
            DanaPumpManageSpecimen()
        },
        GallerySpecimen(id: "composite-omnipod-manage-section", tier: .b) {
            OmniPumpManageSpecimen()
        },
        GallerySpecimen(id: "composite-medtrum-manage-section", tier: .b) {
            MedtrumPumpManageSpecimen()
        },
        GallerySpecimen(id: "composite-onboarding-welcome", tier: .a) {
            OnboardingWelcomeSpecimen()
        },
        GallerySpecimen(id: "composite-placement-guide", tier: .a) {
            PlacementGuideSpecimen()
        },
        GallerySpecimen(id: "composite-login", tier: .b) {
            AccountLoginCompositeSpecimen()
        },
        GallerySpecimen(id: "composite-account-section", tier: .a) {
            AccountSectionCompositeSpecimen()
        }
    ]
}
