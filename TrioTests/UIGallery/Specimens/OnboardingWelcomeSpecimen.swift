import LoopKitUI
import SwiftUI

@testable import AccuChekKit
@testable import G7SensorKitUI
@testable import LibreLoopUI
@testable import SyaiKitUI

/// GALLERY: composite-onboarding-welcome
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiOnboardingView.swift`
/// (SyaiOnboardingView),
/// `AccuChekKit/AccuChekUI/Views/Onboarding/OnboardingView.swift`
/// (OnboardingView), `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7StartupView.swift`
/// (G7StartupView) and
/// `LibreLoop/LibreLoopUI/Views/LibreLoopApplySensorView.swift`
/// (LibreLoopApplySensorView).
///
/// Tier: A for all four. Each screen is internal but constructible, so the
/// kit's own first setup screen renders with empty closures. The navigation
/// chrome is not shown: these screens are pushed by each kit's coordinator, so
/// the toolbar Cancel belongs to the host, not to the composition.
///
/// A composite, not a component: it owns the order of hero, explanation,
/// optional notice, the way into the placement guide and the primary continue.
/// The kits disagree on the container (Syai and AccuChek put the hero in a list
/// section with two stacked buttons; G7 is a title plus a primary pair action
/// and a secondary vendor-app block; LibreLoop is an apply entry with a help
/// button) and on whether the guide affordance exists at all.
struct OnboardingWelcomeSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Syai SyaiOnboardingView - Tier A (hero, explanation, placement guide, continue)") {
                SyaiOnboardingView(onContinue: {}, onShowPlacement: {})
                    .frame(height: 480)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("AccuChek OnboardingView - Tier A (same shape, with the expiry warning)") {
                OnboardingView(manualScan: {}, sensorPlacement: {})
                    .frame(height: 480)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("G7 G7StartupView - Tier A (title, hero, primary pair plus the Dexcom-app block)") {
                G7StartupView(didChoosePairing: {}, didChooseDexcomApp: {}, didCancel: {})
                    .frame(height: 760)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("LibreLoop LibreLoopApplySensorView - Tier A (hero, instructions, help, next)") {
                LibreLoopApplySensorView(onNext: {}, onShowHelp: {}, onCancel: {})
                    .frame(height: 800)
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
