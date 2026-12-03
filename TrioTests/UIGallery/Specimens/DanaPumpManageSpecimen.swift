import LoopKitUI
import SwiftUI
import UIKit

@testable import DanaKit

/// GALLERY: composite-pump-manage-section
///
/// Source: `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift`
/// (body, deliveryStatus, reservoirStatus, the Manage section with
/// pumpManagementActionCard in a LazyVGrid, the Sync section, and the
/// Configuration section).
///
/// Tier: B. `DanaKitSettingsView` needs a `DanaKitSettingsViewModel` and a live
/// `DanaKitPumpManager`, so the screen's manage composition is recomposed here
/// with fixed values, in the kit's order. The pieces that are the kit's own:
/// `ReservoirView` (Tier A, the SwiftUI gauge the Dana settings screen draws at
/// 19x26pt) and the pump artwork from the DanaKitUI catalog, with a symbol
/// fallback when the artwork is missing.
///
/// A composite, not a component: it owns the order of the four pieces the
/// survey named - the delivery/reservoir summary, the action card grid (with the
/// temp basal affordance in its stopped state), the sync row, and the
/// configuration rows - and which of them appear. OmnipodKit and MedtrumKit
/// assemble the same four pieces as plain rows instead of a card grid; those are
/// the two sibling candidates.
struct DanaPumpManageSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors
    @Environment(\.insulinTintColor) private var insulinTintColor

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    pumpImage
                        .resizable()
                        .scaledToFit()
                        .padding(.horizontal)
                        .frame(height: 200)
                    Spacer()
                }

                HStack(alignment: .top) {
                    deliveryStatus
                    Spacer()
                    reservoirStatus
                }
                .padding(.bottom, 5)
            }

            Section {
                LazyVGrid(columns: columns, spacing: 12) {
                    actionCard(
                        title: "Suspend Delivery",
                        systemImage: "pause.circle.fill",
                        iconColor: guidanceColors.warning
                    )
                    actionCard(
                        title: "Set manual temp basal",
                        systemImage: "plus.circle.fill",
                        iconColor: .accentColor
                    )
                }
                .padding(.vertical, 4)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } header: {
                Text(verbatim: "Manage")
            }

            Section {
                HStack {
                    Text(verbatim: "Sync pump data")
                    Spacer()
                }
                HStack {
                    Text(verbatim: "Last sync")
                    Spacer()
                    Text(verbatim: "10:24")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text(verbatim: "Sync")
            }

            Section {
                configurationRow("Insulin Type", value: "NovoRapid")
                configurationRow("Delivery speed", value: "12 s/U")
                configurationRow("User options")
                configurationRow("Reservoir/cannula refill")
            } header: {
                Text(verbatim: "Configuration")
            }
        }
        .listStyle(.insetGrouped)
        .frame(height: 1010)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// The kit's product shot, with the fallback a missing asset deserves.
    private var pumpImage: Image {
        if let uiImage = UIImage(
            named: "danai",
            in: Bundle(for: DanaKitHUDProvider.self),
            compatibleWith: nil
        ) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "sensor.tag.radiowaves.forward")
    }

    /// `deliveryStatus` in its scheduled-basal state: the section title, the
    /// 28pt rate and its unit.
    private var deliveryStatus: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verbatim: "Scheduled Basal")
                .foregroundColor(Color(UIColor.secondaryLabel))
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(verbatim: "1.20")
                    .font(.system(size: 28))
                    .fontWeight(.heavy)
                    .fixedSize()
                Text(verbatim: "U/hr")
                    .foregroundColor(.secondary)
            }
        }
    }

    /// `reservoirStatus`: the kit's own `ReservoirView` at the size the settings
    /// screen gives it, next to the 28pt volume.
    private var reservoirStatus: some View {
        VStack(alignment: .trailing, spacing: 5) {
            Text(verbatim: "Insulin Remaining")
                .foregroundColor(Color(UIColor.secondaryLabel))
            HStack(alignment: .center, spacing: 5) {
                ReservoirView(reservoirLevel: 240, fillColor: insulinTintColor)
                    .frame(width: 19, height: 26)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "240.0")
                        .font(.system(size: 28))
                        .fontWeight(.heavy)
                        .fixedSize()
                    Text(verbatim: "U")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    /// `pumpManagementActionCard`: 28pt symbol over a footnote label, 16pt
    /// vertical padding, a 12pt rounded grouped background.
    private func actionCard(
        title: String,
        systemImage: String,
        iconColor: Color
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 28))
                .foregroundColor(iconColor)

            HStack(spacing: 6) {
                Text(verbatim: title)
                    .font(.footnote.weight(.medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .contentShape(Rectangle())
    }

    /// A Configuration row: label, optional value, disclosure chevron.
    private func configurationRow(_ title: String, value: String? = nil) -> some View {
        HStack(spacing: 5) {
            Text(verbatim: title)
                .foregroundColor(.primary)
            Spacer()
            if let value {
                Text(verbatim: value)
                    .foregroundColor(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: UIFont.systemFontSize, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }
}
