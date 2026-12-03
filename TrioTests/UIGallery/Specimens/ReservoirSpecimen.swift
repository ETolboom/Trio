import LoopKitUI
import SwiftUI
import UIKit

@testable import DanaKit
@testable import OmnipodKit

/// GALLERY: reservoir
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniReservoirView.swift`
/// (OmniReservoirView, a nib-loaded `LevelHUDView`) and
/// `DanaKit/DanaKitUI/Views/ReservoirView.swift` (ReservoirView).
///
/// Tier: A for Dana - a plain SwiftUI view, rendered at a high and a low level
/// with the kit's real mask artwork. A for Omnipod too, but only through a
/// `UIViewRepresentable`: the kit's reservoir is a UIKit HUD view loaded from a
/// nib, so it is instantiated and updated with a fixed level and a fixed date.
/// That formatter runs in the device timezone, which the test scheme pins to
/// Europe/Berlin, so the caption is stable.
///
/// Same idea, different art: a mask that fills to the level. The review question
/// is whether the gauge is shared while the artwork and thresholds stay local.
struct ReservoirSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("Dana ReservoirView - Tier A (240 of 300, 40 of 300)") {
                HStack(alignment: .bottom, spacing: 24) {
                    DanaReservoir(level: 240, color: .accentColor)
                    DanaReservoir(level: 40, color: .orange)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("OmniReservoirView - Tier A (120 U, normal)") {
                HStack(alignment: .bottom, spacing: 24) {
                    // A HUD view keeps the size its nib gives it; stretching the
                    // frame would only add empty space around it.
                    OmniReservoirHUD()
                        .frame(width: 60, height: 92)
                    Text(verbatim: "120 U, normal. UIKit HUD view, nib-loaded; the kit draws it at HUD size.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private struct DanaReservoir: View {
        let level: Double
        let color: Color

        var body: some View {
            ReservoirView(reservoirLevel: level, fillColor: color)
                .frame(width: 88, height: 138)
        }
    }

    /// The Omnipod reservoir, as the HUD renders it, with fixed data.
    private struct OmniReservoirHUD: UIViewRepresentable {
        func makeUIView(context _: Context) -> OmniReservoirView {
            let view = OmniReservoirView.instantiate()
            view.stateColors = StateColorPalette(
                unknown: .gray,
                normal: .systemBlue,
                warning: .systemOrange,
                error: .systemRed
            )
            view.update(
                level: .valid(120),
                at: ReservoirSpecimen.fixedDate,
                reservoirLevelHighlightState: .normal
            )
            return view
        }

        func updateUIView(_: OmniReservoirView, context _: Context) {}
    }

    /// A fixed date, built without reading the clock.
    fileprivate static let fixedDate: Date = {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 1
        components.hour = 12
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.date(from: components) ?? Date(timeIntervalSince1970: 0)
    }()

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
