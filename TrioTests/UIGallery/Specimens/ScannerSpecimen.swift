import G7SensorKit
import LoopKitUI
import SwiftUI

@testable import G7SensorKitUI

/// GALLERY: scanner
///
/// Source: `DanaKit/DanaKitUI/Views/Onboarding/DanaKitScanView.swift`
/// (DanaKitScanView) and
/// `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingView.swift`
/// (G7PairingView).
///
/// Tier: B for both compositions - each needs a live view model, so the rows and
/// the status block are reproduced with fixed data. The G7 sensor hero is Tier A
/// (`G7SensorHero`, the kit's own view), and the list header is LoopKitUI's
/// `SectionHeader`, as in Dana's list.
///
/// The two screens are the same task with different assumptions: Dana assumes a
/// list of candidates the user picks from, G7 assumes one code and a run that
/// works through whatever is in range.
struct ScannerSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("DanaKitScanView - Tier B (list of candidates)") {
                danaList
            }
            section("G7PairingView - Tier B (one code, a run in progress)") {
                g7Pairing
            }
        }
    }

    private var danaList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(label: String(localized: "Scanning", comment: "Scanning text"))
                .padding(.bottom, 6)
            deviceRow(name: "Dana-RS v3 2481", connecting: false)
            Divider().padding(.leading, 16)
            deviceRow(name: "Dana-i 7714", connecting: false)
            Divider().padding(.leading, 16)
            deviceRow(name: "Dana-RS v3 9072", connecting: true)
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func deviceRow(name: String, connecting: Bool) -> some View {
        HStack {
            Text(verbatim: name)
            Spacer()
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

    private var g7Pairing: some View {
        VStack(alignment: .leading, spacing: 24) {
            G7SensorHero(model: .g7)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 10) {
                Text(verbatim: "Searching for sensor…")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text(verbatim: "Looking for 0:12")
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(.secondary)
                Text(
                    verbatim: "Keep your phone near the sensor. A sensor that was recently used by the Dexcom app or another phone can take up to 15 minutes to become available; this screen will keep looking."
                )
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: "If iOS asks to pair with the sensor, tap Pair.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: {}) {
                Text("Cancel", comment: "Button text to cancel G7 setup")
                    .actionButtonStyle(.secondary)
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
