import LoopKit
import LoopKitUI
import SwiftUI

@testable import OmnipodKit

/// GALLERY: insulin-type
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/InsulinTypeConfirmation.swift`
/// (InsulinTypeConfirmation, over LoopKitUI's `InsulinTypeChooser`).
///
/// Tier: A - the kit's own screen via `@testable import`, with the real
/// `InsulinType` cases and Humalog preselected. Dana and Minimed ship the same
/// screen from their own copies.
///
/// The whole screen is a list plus a pinned Continue button, so it is given a
/// fixed height.
struct InsulinTypeSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "Omnipod InsulinTypeConfirmation - Tier A (Humalog preselected)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            InsulinTypeConfirmation(
                initialValue: .humalog,
                supportedInsulinTypes: [.novolog, .humalog, .apidra, .fiasp, .lyumjev],
                didConfirm: { _ in },
                didCancel: {}
            )
            .frame(height: 560)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}
