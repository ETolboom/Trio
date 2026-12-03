import LoopKitUI
import SwiftUI
import UIKit

@testable import OmnipodKit

/// GALLERY: composite-omnipod-manage-section
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift`
/// (body, headerImage, deliveryStatus, reservoir, reservoirStatus,
/// suspendResumeRow, manualTempBasalRow, the Actions section and the
/// Configuration section).
///
/// Tier: B. `OmniSettingsView` needs an `OmniSettingsViewModel` and a live
/// `OmniPumpManager`, so the manage composition is recomposed here with fixed
/// values, in the kit's order. The pieces are the kit's own drawing code: the
/// Pod artwork and the reservoir mask come from the OmnipodKit catalog through
/// `Image(frameworkImage:)`, and the reservoir gauge is the settings screen's
/// `reservoir(filledPercent:fillColor:)` body.
///
/// The sibling of `composite-pump-manage-section`: same four pieces (summary,
/// action affordances, sync, configuration), but Omnipod renders the actions as
/// rows in an Actions section and has no card grid, so the shape is the
/// evidence that this is a composition and not one component.
struct OmniPumpManageSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors
    @Environment(\.insulinTintColor) private var insulinTintColor

    var body: some View {
        List {
            Section {
                headerImage

                HStack(alignment: .top) {
                    deliveryStatus
                    Spacer()
                    reservoirStatus
                }
            }

            Section(header: SectionHeader(label: "Actions")) {
                suspendResumeRow
                manualTempBasalRow
            }

            Section(header: SectionHeader(label: "Configuration")) {
                configurationRow("Notification Settings")
                configurationRow("Confidence Reminders", value: "Beep Once")
                configurationRow("Silence Pod", value: "Never")
                configurationRow("Insulin Type", value: "Humalog")
            }
        }
        .listStyle(.insetGrouped)
        .frame(height: 710)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// `headerImage`: the Pod product shot, 100pt tall.
    private var headerImage: some View {
        VStack(alignment: .center) {
            Image(frameworkImage: "Pod")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 100)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
    }

    /// `deliveryStatus` in its scheduled-basal state.
    private var deliveryStatus: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verbatim: "Scheduled Basal")
                .foregroundColor(Color(UIColor.secondaryLabel))
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(verbatim: "1.20")
                    .font(.system(size: 28))
                    .fontWeight(.heavy)
                    .fixedSize()
                Text(verbatim: "U/hr")
                    .foregroundColor(.secondary)
            }
        }
    }

    /// `reservoirStatus`: the gauge and the 28pt volume.
    private var reservoirStatus: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verbatim: "Insulin Remaining")
                .foregroundColor(Color(UIColor.secondaryLabel))
            HStack {
                reservoir(filledPercent: 0.6, fillColor: insulinTintColor)
                Text(verbatim: "120 U")
                    .font(.system(size: 28))
                    .fontWeight(.heavy)
                    .fixedSize()
            }
        }
    }

    /// The kit's own `reservoir(filledPercent:fillColor:)`: a filled rectangle
    /// masked by the reservoir artwork, with the outline drawn on top.
    private func reservoir(filledPercent: CGFloat, fillColor: Color) -> some View {
        ZStack(alignment: Alignment(horizontal: .center, vertical: .center)) {
            GeometryReader { geometry in
                let offset = geometry.size.height * 0.05
                let fillHeight = geometry.size.height * 0.81
                Rectangle()
                    .fill(fillColor)
                    .mask(
                        Image(frameworkImage: "pod_reservoir_mask_swiftui")
                            .resizable()
                            .scaledToFit()
                    )
                    .mask(
                        Rectangle().path(
                            in: CGRect(
                                x: 0,
                                y: offset + fillHeight - fillHeight * filledPercent,
                                width: geometry.size.width,
                                height: fillHeight * filledPercent
                            )
                        )
                    )
            }
            Image(frameworkImage: "pod_reservoir_swiftui")
                .renderingMode(.template)
                .resizable()
                .foregroundColor(fillColor)
                .scaledToFit()
        }
        .frame(width: 23, height: 32)
    }

    /// `suspendResumeRow` for a running pod: pause glyph and the suspend label.
    private var suspendResumeRow: some View {
        HStack {
            Button(action: {}) {
                HStack {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.accentColor)
                    Text(verbatim: "Suspend Insulin Delivery")
                        .foregroundColor(.accentColor)
                }
            }
            .buttonStyle(.plain)
            Spacer()
        }
    }

    /// `manualTempBasalRow`: the affordance that opens the temp basal entry.
    private var manualTempBasalRow: some View {
        Button(action: {}) {
            Text(verbatim: "Set Temporary Basal Rate")
        }
    }

    /// A Configuration row: label, optional value, disclosure chevron.
    private func configurationRow(_ title: String, value: String? = nil) -> some View {
        HStack {
            Text(verbatim: title)
                .foregroundColor(.primary)
            Spacer()
            if let value {
                Text(verbatim: value)
                    .foregroundColor(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: UIFont.systemFontSize, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }
}
