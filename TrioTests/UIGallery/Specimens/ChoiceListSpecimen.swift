import LoopKitUI
import SwiftUI
import SyaiKit

@testable import OmnipodKit
@testable import SyaiKitUI

/// GALLERY: choice-list
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/PodTypeSelection.swift`
/// (PodTypeChooser, and LoopKitUI's `CheckmarkListItem` it is built from) and
/// `SyaiKit/SyaiKitUI/Views/Settings/SyaiTelemetryTierRow.swift`
/// (SyaiTelemetryTierRow).
///
/// Tier: A - both rows are the kits' own views. Omnipod's `PodTypeChooser` is
/// rendered with its real `PodType` cases, and a disabled `CheckmarkListItem`
/// shows the state Omnipod uses when a Pod type cannot be chosen. Syai's tier
/// row renders its real model, including the "Recommended" badge that only Syai
/// has.
///
/// The shared control is: radio glyph, title, subtitle, optional badge, disabled
/// state. The kits disagree on the badge and on what counts as disabled.
struct ChoiceListSpecimen: View {
    @State private var podType: PodType? = erosType

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("PodTypeChooser - Tier A (selected: Eros)") {
                // In the app this lives in a grouped list section; the rows only
                // look right with the list's insets, so it gets one here.
                List {
                    Section {
                        PodTypeChooser(podType: $podType, o5NotAvailable: false)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .listStyle(.insetGrouped)
                .frame(height: 470)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("CheckmarkListItem - Tier A (disabled)") {
                CheckmarkListItem(
                    title: Text(verbatim: "Omnipod 5"),
                    description: Text(verbatim: "Not available with this app version."),
                    isSelected: .constant(false),
                    isEnabled: false
                )
                .padding(.vertical, 8)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("SyaiTelemetryTierRow - Tier A (Recommended badge)") {
                VStack(spacing: 12) {
                    SyaiTelemetryTierRow(tier: .full, selected: true)
                    SyaiTelemetryTierRow(tier: .standard, selected: false)
                }
                .padding(12)
                .background(Color(UIColor.secondarySystemGroupedBackground))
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
            content()
        }
    }
}
