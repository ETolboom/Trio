import G7SensorKit
import LoopKitUI
import SwiftUI

@testable import G7SensorKitUI
@testable import SyaiKitUI

/// GALLERY: composite-sensor-status-section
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
/// so the section's contents are recomposed here in the kit's real order. What
/// is not copied: the status row is the kit's own `SyaiSensorStatusDisplay`
/// (Tier A) for its icon, title, message and severity colour; the hero is the
/// kit's own `sensor` asset through `Image(imageName:)`; the lifecycle line is
/// the kit's 28pt number plus 4x-scaled `ProgressView`. G7's card is recomposed
/// from `sensorCard` around the kit's own `G7LifecycleBar` (Tier A) and
/// `G7SensorModel.g7.image`.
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

// MARK: - Syai statusSection, recomposed

/// The contents of `statusSection`, in the kit's order: hero and lifecycle in
/// one row, then the status row, then whichever conditional rows apply.
private struct SyaiStatusSectionContent: View {
    enum Style {
        case active
        case warmingUp
    }

    let style: Style

    @Environment(\.guidanceColors) private var guidanceColors

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Image(imageName: "sensor")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                Spacer()
            }
            lifecycleRow.padding(.bottom, 8)
        }

        SyaiStatusRow(status: style == .active ? .ok : .warmingUp)

        if style == .active {
            endSensorRow
        } else {
            officialAppConnectedRow
        }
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

    @ViewBuilder private var endSensorRow: some View {
        Button(action: {}) {
            HStack {
                Spacer()
                Text(verbatim: "End Sensor")
                    .foregroundColor(guidanceColors.critical)
                Spacer()
            }
            .font(.body.weight(.semibold))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var officialAppConnectedRow: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(guidanceColors.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: "Close the Syai App")
                    .fontWeight(.heavy).foregroundStyle(.primary)
                Text(
                    verbatim: "Trio can't reach this sensor yet. It can only talk to one app at a time, so force-quit the official Syai app (swipe it away in the app switcher) to let Trio connect."
                )
                .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

/// `sensorStatusRow`, recomposed around the kit's own status model, so the
/// icon, title, message and severity colour are the kit's.
private struct SyaiStatusRow: View {
    @Environment(\.guidanceColors) private var guidanceColors

    let status: SyaiSensorStatusDisplay

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: status.iconName)
                .foregroundStyle(status.iconColor(guidanceColors))
            VStack(alignment: .leading, spacing: 2) {
                status.title.fontWeight(.heavy).foregroundStyle(.primary)
                status.message.foregroundStyle(.secondary)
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
