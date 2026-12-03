import SwiftUI

@testable import G7SensorKitUI
@testable import SyaiKitUI

/// GALLERY: guide-carousel
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift`
/// (`stepCard`, `illustration`, `callout`) and
/// `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift`
/// (G7ApplyStepCard, G7ApplyStep, G7StepFigure).
///
/// Tier: B for the Syai card - `stepCard` is private, so the numbered badge, the
/// white illustration well and the callouts are recomposed with fixed copy. A
/// for the G7 card: `G7ApplyStepCard` and `G7ApplySteps` are internal but
/// constructible, so the kit's own card renders a real step, figure and note.
///
/// The shared shape is: page dots and back/next/done, one illustration slot, a
/// step counter and a note. Syai puts the note in a tinted box, G7 under an
/// info icon in secondary text.
struct GuideCarouselSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Syai stepCard - Tier B (step 2 of 3)") {
                syaiStepCard
            }
            section("G7ApplyStepCard - Tier A (step 1 of 7, real figure)") {
                G7ApplyStepCard(step: G7ApplySteps.all[0])
                    .frame(height: 560)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private var syaiStepCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text(verbatim: "2")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.accentColor))
                Text("Apply the sensor", comment: "placement step title")
                    .font(.headline)
            }

            illustration

            VStack(alignment: .leading, spacing: 10) {
                SyaiBullet(text: "Press the applicator firmly against the back of your upper arm.")
                SyaiBullet(text: "Squeeze the sides and lift the applicator away in one motion.")

                SyaiCallout(kind: .note, title: "Note") {
                    SyaiBullet(text: "The sensor starts working on its own; there is nothing to switch on.")
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var illustration: some View {
        HStack(spacing: 12) {
            ForEach(["placement_step2"], id: \.self) { name in
                Image(imageName: name)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 180)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func section(
        _ caption: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
            content()
        }
    }
}
