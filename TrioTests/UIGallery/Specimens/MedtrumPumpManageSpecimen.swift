import LoopKitUI
import SwiftUI
import UIKit

@testable import MedtrumKit

/// GALLERY: composite-medtrum-manage-section
///
/// Source: `MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift`
/// (body, patchLifecycle, deliveryStatus, reservoirStatus, the Manage section,
/// and the Configuration section).
///
/// Tier: B. `MedtrumKitSettings` needs a `MedtrumKitSettingsViewModel` and a
/// live `MedtrumKitPumpManager`, so the manage composition is recomposed here
/// with fixed values, in the kit's order. The pieces are the kit's own:
/// `PumpImage` (Tier A), `ReservoirView` (Tier A, the SwiftUI gauge the settings
/// screen draws at 23x32pt), and the 24pt patch-lifecycle numbers.
///
/// The third sibling of `composite-pump-manage-section`: the same four pieces,
/// but Medtrum puts the patch lifecycle between the pump image and the
/// delivery/reservoir pair, and renders the actions as plain rows with the sync
/// row among them rather than in a section of its own.
struct MedtrumPumpManageSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors
    @Environment(\.insulinTintColor) private var insulinTintColor

    var body: some View {
        List {
            Section {
                VStack {
                    PumpImage(is300u: false)
                    patchLifecycle
                }

                HStack(alignment: .top) {
                    deliveryStatus
                    Spacer()
                    reservoirStatus
                }
                .padding(.bottom, 5)
            }

            Section {
                actionRow("Suspend Insulin Delivery")
                actionRow("Sync Patch Data")
                navigationRow("Manual Temp Basal")
                navigationRow("Disconnect")
                valueRow("Patch State", value: "Active")
                valueRow("Last Sync", value: "10:24")
                statusRow
            }

            Section {
                navigationRow("Insulin Type", value: "NovoRapid")
                navigationRow("Patch Settings")
            } header: {
                Text(verbatim: "Configuration")
            }
        }
        .listStyle(.insetGrouped)
        .frame(height: 950)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// `patchLifecycle` in its active state: "Expires in:" with 24pt days and
    /// hours, then the progress bar.
    private var patchLifecycle: some View {
        VStack {
            HStack {
                Text(verbatim: "Expires in:")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(verbatim: "2")
                    .font(.system(size: 24))
                    .fontWeight(.heavy)
                    .foregroundColor(.primary)
                Text(verbatim: "days")
                    .foregroundColor(.secondary)
                Text(verbatim: "6")
                    .font(.system(size: 24))
                    .fontWeight(.heavy)
                    .foregroundColor(.primary)
                Text(verbatim: "hours")
                    .foregroundColor(.secondary)
            }

            ProgressView(value: 0.6)
                .tint(.accentColor)
                .padding(.top, -5)
        }
    }

    /// `deliveryStatus` in its scheduled-basal state.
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

    /// `reservoirStatus`: the kit's own gauge next to the 28pt volume.
    private var reservoirStatus: some View {
        VStack(alignment: .trailing, spacing: 5) {
            Text(verbatim: "Insulin Remaining")
                .foregroundColor(Color(UIColor.secondaryLabel))
            HStack(alignment: .center, spacing: 10) {
                ReservoirView(
                    reservoirLevel: 180,
                    fillColor: insulinTintColor,
                    maxReservoirLevel: 200
                )
                .frame(width: 23, height: 32)

                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "180")
                        .font(.system(size: 28))
                        .fontWeight(.heavy)
                        .fixedSize()
                    Text(verbatim: "U")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    /// A plain action row: label on the left, nothing on the right.
    private func actionRow(_ title: String) -> some View {
        HStack {
            Text(verbatim: title)
            Spacer()
        }
    }

    /// A row that opens another screen.
    private func navigationRow(_ title: String, value: String? = nil) -> some View {
        HStack {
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

    /// A read-only label/value row.
    private func valueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(verbatim: title)
                .foregroundColor(.primary)
            Spacer()
            Text(verbatim: value)
                .foregroundColor(.secondary)
        }
    }

    /// The connection status row: word plus the kit's 10pt dot.
    private var statusRow: some View {
        HStack {
            Text(verbatim: "Status")
                .foregroundColor(.primary)
            Spacer()
            HStack(spacing: 10) {
                Text(verbatim: "Connected")
                Circle()
                    .fill(Color.green)
                    .frame(width: 10, height: 10)
            }
        }
    }
}
