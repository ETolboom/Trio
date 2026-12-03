import G7SensorKit
import LoopKitUI
import SwiftUI

@testable import G7SensorKitUI

/// GALLERY: scanner-pairing
///
/// Source: `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingView.swift`
/// (`G7PairingView`: `sensorHero`, `status`, `buttons`) with the strings its
/// view model supplies (`G7PairingViewModel.statusTitle`, `statusDetail`, and
/// the failure reasons from `G7PairingService` / `G7PairingPlanner`).
/// `SyaiKitUI`'s `SyaiApplicatorScannerView` is the other take on the same
/// task: read a code, then connect to whatever accepts it.
///
/// Tier: B for the composition - it needs a live view model for `state`,
/// `scanStartedAt` and the failure reason, so the three states are reproduced
/// with fixed data and the kit's own copy. Tier A for the hero: `G7SensorHero`
/// is the kit's view, with its own success and failure badges.
///
/// Why three states: a pairing code does not identify a sensor over the air, so
/// the run works through whatever is in range until one accepts the code. The
/// screen has to show that it is still working (the elapsed time), that a
/// candidate answered (the handshake), and what happens when none does (the
/// retry, which is the only way out of a failed run). The pulse rings are off
/// in every state: they are driven by the clock, and a snapshot must not read
/// it.
struct ScannerPairingSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            section("G7PairingView - scanning, nothing found yet") {
                scanning
            }
            section("G7PairingView - a sensor answered, handshake running") {
                connecting
            }
            section("G7PairingView - failed: retry or change the code") {
                failed
            }
        }
    }

    private var scanning: some View {
        VStack(alignment: .leading, spacing: 24) {
            hero
            status(
                title: "Searching for sensor…",
                elapsed: "Looking for 0:12",
                detail: "Keep your phone near the sensor. A sensor that was recently used by the Dexcom app or another phone can take up to 15 minutes to become available; this screen will keep looking.",
                hint: "If iOS asks to pair with the sensor, tap Pair."
            )
            cancelButton
        }
    }

    private var connecting: some View {
        VStack(alignment: .leading, spacing: 24) {
            hero
            status(
                title: "Connecting…",
                elapsed: "Looking for 2:04",
                detail: "Checking the sensors in range. This can take a few minutes.",
                hint: "If iOS asks to pair with the sensor, tap Pair."
            )
            cancelButton
        }
    }

    private var failed: some View {
        VStack(alignment: .leading, spacing: 24) {
            G7SensorHero(model: .g7, outcome: .failed)
                .frame(maxWidth: .infinity)
            status(
                title: "Pairing Failed",
                elapsed: nil,
                detail: "Could not pair with any sensor in range.",
                hint: nil
            )
            VStack(spacing: 10) {
                Button(action: {}) {
                    Text("Try Again", comment: "Button title to retry pairing")
                        .actionButtonStyle(.primary)
                }
                Button(action: {}) {
                    Text("Change Code", comment: "Button title to go back and edit the pairing code")
                        .actionButtonStyle(.secondary)
                }
            }
        }
    }

    private var hero: some View {
        G7SensorHero(model: .g7)
            .frame(maxWidth: .infinity)
    }

    private func status(
        title: String,
        elapsed: String?,
        detail: String,
        hint: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: title)
                .font(.title2)
                .fontWeight(.semibold)
            if let elapsed {
                Text(verbatim: elapsed)
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            Text(verbatim: detail)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let hint {
                Text(verbatim: hint)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var cancelButton: some View {
        Button(action: {}) {
            Text("Cancel", comment: "Button text to cancel G7 setup")
                .actionButtonStyle(.secondary)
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
