import LoopKitUI
import SwiftUI

@testable import AccuChekKit
@testable import SyaiKitUI

/// GALLERY: status-display
///
/// Source: `SyaiKit/SyaiKitUI/Models/SyaiSensorStatusDisplay.swift`
/// (SyaiSensorStatusDisplay) and
/// `AccuChekKit/AccuChekUI/Models/SensorStatusDisplay.swift`
/// (SensorStatusDisplay), whose presentation lives in the private extension at
/// `AccuChekKit/AccuChekUI/Views/Settings/SettingsView.swift:300`.
///
/// Tier: A for Syai - the enum carries icon, title, message and colour, so the
/// kit's own model is rendered. Tier A/B for AccuChek: the cases and `severity`
/// are the kit's own enum, but the icon/title/message mapping is `private` in
/// `SettingsView.swift`, so it is reproduced here (copied strings, same
/// severity-to-colour rule) rather than imported.
///
/// Both are the same idea: a nine-ish state enum mapping severity to an icon, a
/// colour, a title and a message. Laid out as one grid so the two vocabularies
/// can be compared case by case.
struct StatusDisplaySpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(verbatim: "SyaiSensorStatusDisplay - Tier A (every case)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            ForEach(Array(SyaiSensorStatusDisplay.allCases.enumerated()), id: \.offset) { _, status in
                SyaiStatusRow(status: status)
            }

            Divider()

            Text(verbatim: "AccuChek SensorStatusDisplay - Tier A cases, Tier B presentation (every case)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            ForEach(Array(SensorStatusDisplay.allCases.enumerated()), id: \.offset) { _, status in
                AccuChekStatusRow(status: status)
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

private struct AccuChekStatusRow: View {
    @Environment(\.guidanceColors) private var guidanceColors

    let status: SensorStatusDisplay

    var body: some View {
        let presentation = status.galleryPresentation
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: presentation.iconName)
                .foregroundStyle(color(for: status.severity))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: presentation.title).fontWeight(.heavy).foregroundStyle(.primary)
                Text(verbatim: presentation.message).foregroundStyle(.secondary)
            }
        }
    }

    /// Same rule as the kit's private `iconColor(_:)`.
    private func color(for severity: SensorStatusSeverity) -> Color {
        switch severity {
        case .neutral: return .secondary
        case .good: return .green
        case .warning: return guidanceColors.warning
        case .critical: return guidanceColors.critical
        }
    }
}

private struct AccuChekPresentation {
    let iconName: String
    let title: String
    let message: String
}

private extension SensorStatusDisplay {
    /// Copied from the private extension in
    /// `AccuChekKit/AccuChekUI/Views/Settings/SettingsView.swift`, with
    /// `calibrationTime` fixed at nil (the no-time copy).
    var galleryPresentation: AccuChekPresentation {
        switch self {
        case .connecting:
            return AccuChekPresentation(
                iconName: "arrow.triangle.2.circlepath",
                title: "Connecting",
                message: "Establishing a connection to your sensor."
            )
        case .ok:
            return AccuChekPresentation(
                iconName: "checkmark.circle.fill",
                title: "Sensor OK",
                message: "Your sensor is functioning normally."
            )
        case .trendMode(calibrationDue: false):
            return AccuChekPresentation(
                iconName: "hourglass",
                title: "Trend Mode",
                message: "Your sensor is warming up."
            )
        case .trendMode(calibrationDue: true):
            return AccuChekPresentation(
                iconName: "drop.circle.fill",
                title: "Trend Mode",
                message: "Calibrate now to start using your sensor."
            )
        case .therapyMode(calibrationDue: false):
            return AccuChekPresentation(
                iconName: "drop.circle",
                title: "Therapy Mode",
                message: "Calibrate again to keep your sensor in therapy mode."
            )
        case .therapyMode(calibrationDue: true):
            return AccuChekPresentation(
                iconName: "drop.circle.fill",
                title: "Therapy Mode",
                message: "Calibrate now to keep your sensor in therapy mode."
            )
        case .temperature:
            return AccuChekPresentation(
                iconName: "thermometer.medium",
                title: "Sensor Temperature",
                message: "Your sensor is outside its operating temperature range. Move somewhere it can return to normal."
            )
        case .batteryLow:
            return AccuChekPresentation(
                iconName: "battery.25",
                title: "Sensor Battery Low",
                message: "Your sensor battery is running low. Start a new one as soon as possible."
            )
        case .expired:
            return AccuChekPresentation(
                iconName: "exclamationmark.triangle.fill",
                title: "Sensor Expired",
                message: "Your sensor has expired. Start a new one as soon as possible."
            )
        case .malfunction:
            return AccuChekPresentation(
                iconName: "exclamationmark.triangle.fill",
                title: "Sensor Malfunction",
                message: "Your sensor is malfunctioning. Start a new one as soon as possible."
            )
        case .readingsUnavailable:
            return AccuChekPresentation(
                iconName: "exclamationmark.triangle.fill",
                title: "Sensor Readings Unavailable",
                message: "This could be due to compression or connection loss. Wait for it to resolve, or replace the sensor if it persists."
            )
        }
    }
}
