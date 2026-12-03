import G7SensorKit
import LoopKitUI
import SwiftUI
import TesseraUI

@testable import G7SensorKitUI
@testable import SyaiKitUI

/// GALLERY: composite-device-status-section
///
/// Source: `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift`
/// (statusSection, sensorLifecycleRow, sensorStatusRow, officialAppConnectedRow,
/// endSensorRow) and
/// `G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift` (sensorCard, the
/// section around it, and sessionMessage). Equivalents that stay in the survey:
/// OmnipodKit's pod status with reservoir and MedtrumKit's patchLifecycle.
///
/// Tier: B for both shapes. `statusSection` is a private @ViewBuilder on
/// `SyaiSettingsView` and needs a live `SyaiCGMManager` behind its view model,
/// so the fixed data is supplied here. Since the adoption, the Syai half renders
/// TesseraUI's `DeviceStatusSection` itself: Syai's data (`SyaiSensorStatusDisplay`,
/// Tier A), Syai's `sensor` asset through `Image(imageName:)`, Syai's lifecycle
/// view and Syai's notice copy, with the composite owning the order and the
/// rows. G7's card is recomposed from `sensorCard` around the kit's own
/// `G7LifecycleBar` (Tier A) and `G7SensorModel.g7.image`.
///
/// This is a composite, not a component: it owns the order (art, lifecycle,
/// status, notices, end action) and which rows appear. The two shapes below are
/// the point - Syai stacks everything into one section, G7 puts the card above a
/// separate sensor section - so the shared thing is the arrangement, not the
/// container.
///
/// Nothing here reads the clock: every value is fixed, and G7's clock-driven
/// "Last reading" age row (a `TimelineView` countdown in the real card) is left
/// out rather than faked.
struct SensorStatusSectionSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Syai statusSection - Tier B (active, destructive end row)") {
                List {
                    Section {
                        SyaiStatusSectionContent(style: .active)
                    }
                }
                .listStyle(.insetGrouped)
                .frame(height: 400)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("Syai statusSection - Tier B (warming up, official-app notice)") {
                List {
                    Section {
                        SyaiStatusSectionContent(style: .warmingUp)
                    }
                }
                .listStyle(.insetGrouped)
                .frame(height: 520)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("G7 sensorCard + sessionMessage - Tier B (card above the section)") {
                List {
                    Section {
                        G7SensorCardContent()
                    }
                }
                .listStyle(.insetGrouped)
                .frame(height: 440)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

// MARK: - Syai statusSection, adopted

/// `statusSection` as it is now: the kit hands its rows to TesseraUI's
/// `DeviceStatusSection`. The data is Syai's own `SyaiSensorStatusDisplay`, the
/// hero is the kit's `sensor` asset through `Image(imageName:)`, the lifecycle
/// line is the kit's 28pt number plus 4x-scaled `ProgressView`, and the notice
/// copy is the kit's; the order, the status row, the notice row and the
/// destructive end action are the composite's.
///
/// This is the post-adoption render. The pre-adoption one - a hand-built hero,
/// lifecycle row, status row, centred end row and hand-built notice row - is in
/// this file's history at the `ui-composite-verdicts/integration` commit.
private struct SyaiStatusSectionContent: View {
    enum Style {
        case active
        case warmingUp
    }

    let style: Style

    var body: some View {
        DeviceStatusSection(
            status: status.deviceStatus,
            deviceImage: Image(imageName: "sensor"),
            deviceFallback: Self.artworkFallback,
            lifecycle: DeviceSlot { lifecycleRow },
            notices: notices,
            endAction: style == .active ? {} : nil,
            endActionTitle: String(localized: "End Sensor", comment: "end sensor")
        )
    }

    private var status: SyaiSensorStatusDisplay {
        switch style {
        case .active: return .ok
        case .warmingUp: return .warmingUp
        }
    }

    /// The fallback the composite requires: the same symbol `Image(imageName:)`
    /// uses when the bundle carries no artwork.
    private static var artworkFallback: Image {
        Image(systemName: "sensor.tag.radiowaves.forward")
    }

    private var notices: [DeviceNotice] {
        guard style == .warmingUp else { return [] }
        return [
            DeviceNotice(
                id: "official-app",
                kind: .warning,
                title: String(localized: "Close the Syai App", comment: "official app connected title"),
                message: String(
                    localized: "Trio can't reach this sensor yet. It can only talk to one app at a time, so force-quit the official Syai app (swipe it away in the app switcher) to let Trio connect.",
                    comment: "official app connected message (1: appName)"
                )
            )
        ]
    }

    @ViewBuilder private var lifecycleRow: some View {
        switch style {
        case .active:
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .lastTextBaseline) {
                    Text(verbatim: "Sensor expires in:").foregroundColor(.secondary)
                    Spacer()
                    Text(verbatim: "9").font(.system(size: 28)).fontWeight(.heavy)
                    Text(verbatim: "days").foregroundColor(.secondary)
                    Text(verbatim: "3").font(.system(size: 28)).fontWeight(.heavy)
                    Text(verbatim: "hrs").foregroundColor(.secondary)
                }
                SwiftUI.ProgressView(value: 0.72)
                    .scaleEffect(x: 1, y: 4, anchor: .center).padding(.top, 7)
            }
        case .warmingUp:
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .lastTextBaseline) {
                    Text(verbatim: "Warming up:").foregroundColor(.secondary)
                    Spacer()
                    Text(verbatim: "12").font(.system(size: 28)).fontWeight(.heavy)
                    Text(verbatim: "min remaining").foregroundColor(.secondary)
                }
                SwiftUI.ProgressView(value: 0.4)
                    .scaleEffect(x: 1, y: 4, anchor: .center).padding(.top, 7)
            }
        }
    }
}

// MARK: - G7 sensorCard + sessionMessage, recomposed

/// `sensorCard` in its warmup state, then the `sessionMessage` row that G7 puts
/// in the same section. The kit's own bar and model image are used; the reading
/// age is a fixed string rather than the real `TimelineView` countdown.
private struct G7SensorCardContent: View {
    @Environment(\.guidanceColors) private var guidanceColors
    @Environment(\.glucoseTintColor) private var glucoseTintColor

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            G7SensorModel.g7.image
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: "Warmup completes in")
                        .foregroundColor(.secondary)
                    Spacer()
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(verbatim: "30")
                            .font(.system(size: 28, weight: .bold))
                        Text(verbatim: "min")
                            .foregroundColor(.secondary)
                    }
                }
                G7LifecycleBar(progress: 0.1, color: glucoseTintColor)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(verbatim: "Last reading")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack(alignment: .center) {
                    HStack(spacing: 8) {
                        outlinedBadge(systemName: "clock", color: glucoseTintColor)
                        Text(verbatim: "Sensor Warmup")
                            .font(.headline)
                            .lineLimit(2)
                    }
                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)

        Text(
            verbatim: "Your sensor is warming up. You will not receive alerts, alarms, or glucose readings during the 30-minute warmup."
        )
        .font(.subheadline)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The hollow badge `sensorCard` uses for states that are pending rather
    /// than alarming.
    private func outlinedBadge(systemName: String, color: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(color)
            .frame(width: 28, height: 28)
            .overlay(Circle().stroke(color, lineWidth: 2))
            .accessibilityHidden(true)
    }
}
