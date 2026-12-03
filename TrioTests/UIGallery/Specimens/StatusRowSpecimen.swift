import LoopKitUI
import SwiftUI

@testable import SyaiKitUI

/// GALLERY: status-row
///
/// Source: `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift`
/// (sensorStatusRow).
///
/// Tier: B - the row is a private helper on `SyaiSettingsView`, so the
/// composition is reproduced here with fixed statuses. The status model it
/// renders is Syai's own `SyaiSensorStatusDisplay` (Tier A), so the icons,
/// titles, messages and severity colours are the kit's, not copies.
///
/// This is the shape every kit repeats: icon, heavy title, secondary message,
/// top-aligned. The review question is whether the severity vocabulary can be
/// shared while the copy stays per kit.
struct StatusRowSpecimen: View {
    private let statuses: [SyaiSensorStatusDisplay] = [
        .ok,
        .warmingUp,
        .signalLost,
        .expired,
        .notActivated
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(verbatim: "Syai sensorStatusRow - Tier B (model: Tier A)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            ForEach(Array(statuses.enumerated()), id: \.offset) { _, status in
                SyaiStatusRow(status: status)
            }
        }
    }
}

private struct SyaiStatusRow: View {
    @Environment(\.guidanceColors) private var guidanceColors

    let status: SyaiSensorStatusDisplay

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: status.iconName)
                .foregroundStyle(status.iconColor(guidanceColors))
            VStack(alignment: .leading, spacing: 2) {
                // `SyaiSensorStatusDisplay.title`/`.message` are `String` since
                // the kit adopted TesseraUI's `DeviceStatusSection`, which
                // carries plain strings; the rows render them as they always did.
                Text(status.title).fontWeight(.heavy).foregroundStyle(.primary)
                Text(status.message).foregroundStyle(.secondary)
            }
        }
    }
}
