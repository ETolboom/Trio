import LoopKitUI
import SwiftUI

@testable import G7SensorKitUI

/// GALLERY: lifecycle-bar
///
/// Source: `G7SensorKit/G7SensorKitUI/Views/G7LifecycleBar.swift` (G7LifecycleBar)
/// and `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift`
/// (sensorLifecycleRow).
///
/// Tier: A for `G7LifecycleBar` - the kit's own view. B for the Syai row, a
/// private helper inside `SyaiSettingsView`; its composition is reproduced here
/// with fixed values (a 28pt heavy number, a secondary unit label, and a
/// `ProgressView` scaled 4x vertically).
///
/// The two are the same idea drawn twice: a capsule countdown versus a
/// number-plus-bar readout. Both are shown so the review can decide which one
/// becomes the shared lifecycle bar.
struct LifecycleBarSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("G7LifecycleBar - Tier A (early, mid, expired)") {
                VStack(alignment: .leading, spacing: 12) {
                    G7LifecycleBar(progress: 0.18, color: .green)
                    G7LifecycleBar(progress: 0.62, color: .orange)
                    G7LifecycleBar(progress: 1.0, color: .red)
                }
            }

            section("Syai sensorLifecycleRow - Tier B (warming up)") {
                SyaiLifecycleRow(state: .warmingUp(minutes: 12, progress: 0.4))
            }

            section("Syai sensorLifecycleRow - Tier B (active)") {
                SyaiLifecycleRow(state: .active(days: 4, hours: 6, progress: 0.72))
            }

            section("Syai sensorLifecycleRow - Tier B (expired)") {
                SyaiLifecycleRow(state: .expired)
            }
        }
    }

    private func section(
        _ caption: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
            content()
        }
    }
}

/// The Syai row, recomposed. Values are fixed; nothing here reads the clock.
private struct SyaiLifecycleRow: View {
    enum State {
        case warmingUp(minutes: Int, progress: Double)
        case active(days: Int, hours: Int, progress: Double)
        case expired
    }

    @Environment(\.guidanceColors) private var guidanceColors

    let state: State

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline
            bar
        }
    }

    @ViewBuilder private var headline: some View {
        switch state {
        case let .warmingUp(minutes, _):
            HStack(alignment: .lastTextBaseline) {
                Text("Warming up:", comment: "warming up").foregroundColor(.secondary)
                Spacer()
                number(verbatim: minutes)
                Text("min remaining", comment: "min remaining").foregroundColor(.secondary)
            }
        case let .active(days, hours, _):
            HStack(alignment: .lastTextBaseline) {
                Text("Sensor expires in:", comment: "expires in").foregroundColor(.secondary)
                Spacer()
                number(verbatim: days)
                Text("days", comment: "days").foregroundColor(.secondary)
                number(verbatim: hours)
                Text("hrs", comment: "hours").foregroundColor(.secondary)
            }
        case .expired:
            HStack {
                Text("Sensor expired!", comment: "expired").foregroundColor(guidanceColors.critical)
                Spacer()
            }
        }
    }

    @ViewBuilder private var bar: some View {
        switch state {
        case let .warmingUp(_, progress):
            progressView(value: progress)
        case let .active(_, _, progress):
            progressView(value: progress)
        case .expired:
            progressView(value: 1).tint(guidanceColors.critical)
        }
    }

    private func progressView(value: Double) -> some View {
        ProgressView(value: value)
            .scaleEffect(x: 1, y: 4, anchor: .center)
            .padding(.top, 7)
    }

    private func number(verbatim value: Int) -> Text {
        Text(verbatim: "\(value)")
            .font(.system(size: 28))
            .fontWeight(.heavy)
    }
}
