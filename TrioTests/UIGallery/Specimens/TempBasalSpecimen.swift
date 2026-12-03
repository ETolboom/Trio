import SwiftUI

@testable import DanaKit

/// GALLERY: temp-basal
///
/// Source: `DanaKit/DanaKitUI/Views/Settings/ManualTempBasalEntryView.swift`
/// (ManualTempBasalEntryView).
///
/// Tier: A - the kit's own screen via `@testable import`, given a fixed
/// scheduled basal and an enact closure that does nothing. The rate and
/// duration pickers are the real wheel pickers with Dana's real ladders
/// (0-200% in steps of 10, 15 minutes to 24 hours).
///
/// The screen is a navigation view with a list, so it is given a fixed height
/// here; the wheel rows below the fold are what scrolling is for.
struct TempBasalSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "Dana ManualTempBasalEntryView - Tier A (scheduled basal 1.00 U/hr)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            ManualTempBasalEntryView(
                currentScheduledBasal: 1.0,
                enactBasal: { _, _, completion in completion(nil) },
                didCancel: {}
            )
            .frame(height: 620)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}
