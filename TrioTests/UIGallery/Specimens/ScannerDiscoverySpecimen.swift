import LoopKitUI
import SwiftUI

/// GALLERY: scanner-discovery
///
/// Source: `DanaKit/DanaKitUI/Views/Onboarding/DanaKitScanView.swift`
/// (`DanaKitScanView`: the `List`, the `Section(header: SectionHeader(label:))`
/// that says Scanning or Connecting, and one `Button` per scanned device that
/// connects to it, with `NavigationLink.empty` as the affordance and
/// `ActivityIndicator` on the row being connected). `AccuChekKit`'s `ScanView`
/// and Eversense's `EversenseScanView` are the same shape with their own
/// chrome.
///
/// Tier: B - the view needs a live `DanaKitScanViewModel` (a `@Published` array
/// of discovered peripherals), so the list is recomposed here with fixed data:
/// the grouped container, the section header, and one row per device.
///
/// Two things on the rows are the review's additions to `DeviceDiscoveryList`,
/// not a reproduction of a kit: the RSSI the advertisement carried, and the
/// empty state. No kit renders either today - Dana, AccuChek and Eversense show
/// an unadorned list and, while nothing has been found, an empty section - so a
/// user cannot tell "nothing found yet" from "still looking" or "this one is out
/// of range". The review asked for both, so the specimen shows both; the copy is
/// fixed here because the component takes it from the kit.
struct ScannerDiscoverySpecimen: View {
    /// The devices a Dana scan reports, with the signal strength the
    /// advertisement carried. Fixed, in a stable order.
    private let devices: [(name: String, rssi: Int)] = [
        ("Dana-RS v3 2481", -58),
        ("Dana-i 7714", -71),
        ("Dana-RS v3 9072", -83)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("DanaKitScanView - found devices: the user picks one, the picked row spins while it connects") {
                deviceList(connectingTo: "Dana-RS v3 9072")
            }
            section("empty state - still scanning, nothing found yet") {
                emptyState
            }
        }
    }

    private func deviceList(connectingTo: String?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                label: connectingTo == nil
                    ? String(localized: "Scanning", comment: "Scanning text")
                    : String(localized: "Connecting", comment: "Connecting text")
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 6)

            ForEach(Array(devices.enumerated()), id: \.offset) { index, device in
                if index > 0 {
                    Divider().padding(.leading, 16)
                }
                deviceRow(
                    name: device.name,
                    rssi: device.rssi,
                    connecting: device.name == connectingTo
                )
            }
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func deviceRow(name: String, rssi: Int, connecting: Bool) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: name)
            Spacer(minLength: 8)
            // The review's addition: how strong the advertisement was, so the
            // user can tell which of two Dana pumps is the one in the room.
            Text(verbatim: "\(rssi) dBm")
                .font(.footnote.monospacedDigit())
                .foregroundColor(.secondary)
            if connecting {
                ActivityIndicator(isAnimating: .constant(true), style: .medium)
            } else {
                // Dana uses LoopKitUI's `NavigationLink.empty` here; it is
                // internal, so the same chevron is drawn directly.
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    /// The other review addition: what the list shows before it has anything to
    /// show. Dana and Eversense leave the section empty, which reads as a bug.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(label: String(localized: "Scanning", comment: "Scanning text"))
                .padding(.horizontal, 16)
                .padding(.bottom, 6)

            HStack(spacing: 12) {
                ActivityIndicator(isAnimating: .constant(true), style: .medium)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "Looking for Dana pumps…")
                    Text(verbatim: "Keep the pump near the phone. Nothing found yet.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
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
