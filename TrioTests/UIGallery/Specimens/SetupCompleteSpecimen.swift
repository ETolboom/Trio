import G7SensorKit
import SwiftUI

@testable import G7SensorKitUI
@testable import OmnipodKit

/// GALLERY: setup-complete
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/SetupCompleteView.swift`
/// (SetupCompleteView) and
/// `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingSuccessView.swift`
/// (G7PairingSuccessView).
///
/// Tier: A for both - the types are internal but constructible, so the kit's own
/// screens render. Each is a scroll view with a pinned primary button, so each
/// is given a fixed height here; the content below the fold is what scrolling is
/// for, not a missing part of the specimen. Nothing reads the clock: the
/// reminder date is nil and the warm-up duration is unknown, which is the
/// "no reminder yet / warm-up not reported yet" copy in both screens.
///
/// The shared shape is: hero, title, body, an optional card, one primary button.
struct SetupCompleteSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Omnipod SetupCompleteView - Tier A") {
                SetupCompleteView(
                    scheduledReminderDate: nil,
                    dateFormatter: Self.reminderDateFormatter,
                    allowedDates: [],
                    onSaveScheduledExpirationReminder: nil,
                    didFinish: {},
                    didRequestDeactivation: {}
                )
                .frame(height: 620)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("G7PairingSuccessView - Tier A") {
                G7PairingSuccessView(
                    model: .g7,
                    deviceName: nil,
                    hasNextStep: false,
                    warmup: G7PairingWarmupModel(cgmManager: nil),
                    didFinish: {}
                )
                .frame(height: 620)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    /// Fixed locale and timezone; the screen only formats dates it is given, and
    /// it is given none.
    private static let reminderDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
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
