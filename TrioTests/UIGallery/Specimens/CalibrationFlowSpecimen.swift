import LoopKitUI
import SwiftUI

/// GALLERY: calibration-flow
///
/// Source: `G7SensorKit/G7SensorKitUI/Views/Calibration/G7CalibrationFlowView.swift`
/// (`G7CalibrationWhyView` with `G7CalibrationWhyContent` and
/// `calibrationAdviceRow`; `G7CalibrationEntryView`, including its
/// `largeDifferenceMgdl` = 40 threshold, the warning-coloured Difference row and
/// the "Large Difference" alert).
///
/// Tier: B - every page in the flow is driven by a live `G7SettingsViewModel`
/// (`lastGlucoseMgdl`, `mgdl(fromDisplayValue:)`, `formatGlucose(mgdl:)`), and
/// the advice content is a private struct, so the pages are recomposed here with
/// fixed values: sensor 118 mg/dL, meter 130 (+12, normal) and meter 72 (-46,
/// the large-difference state). The buttons are the real `ActionButtonStyle`.
///
/// The alert itself cannot be rendered by the snapshot helper, so its message is
/// shown as the inline warning banner the entry page would put above the
/// Calibrate button, with the same wording.
struct CalibrationFlowSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors

    private static let sensorMgdl = 118
    private static let largeDifferenceMgdl = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("G7CalibrationWhyView - Tier B (the advice page)") {
                advicePage
            }

            section("G7CalibrationEntryView - Tier B (+12 mg/dL, normal)") {
                entryPage(meterMgdl: 130)
            }

            section("G7CalibrationEntryView - Tier B (-46 mg/dL, large difference)") {
                VStack(alignment: .leading, spacing: 10) {
                    entryPage(meterMgdl: 72)
                    largeDifferenceWarning
                }
            }
        }
    }

    // MARK: Advice page

    private var advicePage: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(systemName: "drop.fill")
                    .font(.largeTitle)
                    .foregroundColor(.accentColor)
                Text("Before You Calibrate", comment: "Calibration why-page: navigation title and header text")
                    .font(.title2)
                    .fontWeight(.semibold)
            }

            Text(
                verbatim: "The G7 is factory calibrated and does not need calibrating. Calibrating tells the sensor to trust your meter over itself, so it is only worth doing when a small, steady offset has been there for hours and you have confirmed it with more than one fingerstick."
            )
            .fixedSize(horizontal: false, vertical: true)

            adviceRow(
                icon: "exclamationmark.triangle",
                title: "A big difference is a reason for caution, not a reason to calibrate",
                body: "A large gap is usually temporary: pressure on the sensor while you sleep, a new sensor still settling, or a fast change the sensor has not caught up with. Calibrating to it makes a big correction to the algorithm, and when the cause passes the readings swing just as far the other way. Wait it out and check again; if the gap stays large, replace the sensor."
            )

            Button(action: {}) {
                Text("Continue", comment: "Button title to continue")
                    .actionButtonStyle(.primary)
            }
        }
    }

    private func adviceRow(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: title)
                    .font(.headline)
                Text(verbatim: body)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Entry page

    private func entryPage(meterMgdl: Int) -> some View {
        let difference = meterMgdl - Self.sensorMgdl
        let isLarge = abs(difference) >= Self.largeDifferenceMgdl

        return VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                entryRow("Sensor Reading") {
                    Text(verbatim: "\(Self.sensorMgdl) mg/dL")
                        .foregroundColor(.secondary)
                }
                Divider().padding(.leading, 16)
                entryRow("Meter Value") {
                    Text(verbatim: "\(meterMgdl) mg/dL")
                        .foregroundColor(.secondary)
                }
                Divider().padding(.leading, 16)
                entryRow("Difference") {
                    Text(verbatim: (difference >= 0 ? "+" : "−") + "\(abs(difference)) mg/dL")
                        .foregroundColor(isLarge ? guidanceColors.warning : .secondary)
                }
            }
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 10) {
                Text(verbatim: "The G7 is factory calibrated. Calibrate only when glucose is steady.")
                Button(action: {}) {
                    Label("Read Before Calibrating", systemImage: "info.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .font(.footnote)
            .foregroundColor(.secondary)
            .padding(.top, 10)

            Button(action: {}) {
                Text("Calibrate", comment: "Button title to send the calibration")
                    .actionButtonStyle(.primary)
            }
            .padding(.top, 12)
        }
    }

    private func entryRow(_ title: String, @ViewBuilder value: () -> some View) -> some View {
        HStack {
            Text(verbatim: title)
            Spacer()
            value()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    /// The "Large Difference" alert, rendered as the banner the entry page shows
    /// above the Calibrate button (an alert cannot be snapshotted).
    private var largeDifferenceWarning: some View {
        Label {
            Text(
                verbatim: "The meter value is 46 mg/dL from the sensor reading. A gap this large is usually temporary, and calibrating to it makes a large correction that swings the readings the other way once the cause passes. Wait and check again; keep any calibration within 40 mg/dL of the reading, or replace the sensor if the gap stays this large."
            )
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(guidanceColors.warning)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(guidanceColors.warning.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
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
