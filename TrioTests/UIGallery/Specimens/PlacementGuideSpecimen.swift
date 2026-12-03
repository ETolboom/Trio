import LoopKitUI
import SwiftUI

@testable import AccuChekKit
@testable import G7SensorKitUI
@testable import LibreLoopUI
@testable import SyaiKitUI

/// GALLERY: composite-placement-guide
///
/// Source: `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift`
/// (G7ApplyStepCard, G7ApplySteps, G7StepFigure),
/// `LibreLoop/LibreLoopUI/Views/LibreLoopApplyHelpPagerView.swift`
/// (HelpStepCard, LibreLoopApplyHelpPagerView),
/// `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift`
/// (stepCard, callout, footer) and
/// `AccuChekKit/AccuChekUI/Views/Onboarding/SensorPlacementView.swift`
/// (SensorPlacementView).
///
/// Tier: A for all four. The step cards and the pagers are internal but
/// constructible, so the kit's own guide renders. G7 and LibreLoop are shown as
/// one step page (the pager itself needs no state machine to render its first
/// page); Syai's `SyaiSensorPlacementView` is rendered whole, which shows its
/// custom dots and back/next footer; AccuChek's is one scrolling list of
/// sections, so the frame shows the first two step pages and the rest is what
/// scrolling is for.
///
/// A composite, not a component: the guide owns the order figure, section
/// label, title, body, note, and the affordance around it. G7 and LibreLoop page
/// with a TabView, Syai pages with custom dots, AccuChek does not page at all.
struct PlacementGuideSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("G7 G7ApplyStepCard - Tier A (step 1 of 7, real figure and note)") {
                G7ApplyStepCard(step: G7ApplySteps.all[0])
                    .frame(height: 520)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("LibreLoop HelpStepCard - Tier A (step 1 of 6, centred body, no callout box)") {
                HelpStepCard(
                    step: HelpStep(
                        title: "STEP 1",
                        image: .asset("ApplySensorStep1"),
                        body: "Select a site on the back of your upper arm.",
                        note: "Avoid scars, moles, stretch marks, lumps, and insulin injection sites. Rotate sites between applications."
                    )
                )
                .frame(height: 520)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("Syai SyaiSensorPlacementView - Tier A (step 1 of 5, custom dots and back/next)") {
                SyaiSensorPlacementView(onDone: {})
                    .frame(height: 880)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("AccuChek SensorPlacementView - Tier A (one scrolling list of step sections)") {
                SensorPlacementView()
                    .frame(height: 780)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private func section(
        _ caption: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
