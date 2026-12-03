import LoopKitUI
import SwiftUI

/// GALLERY: action-cards
///
/// Source: `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift`
/// (`pumpManagementActionCard`, used in a two-column `LazyVGrid` at
/// `DanaKitSettingsView.swift:204`).
///
/// Tier: B - the card is a private method on the settings view, so it is
/// recomposed here with fixed titles and icons: 28pt symbol over a footnote
/// label, 16pt vertical padding, a 12pt rounded grouped background, and 0.4
/// opacity when disabled.
///
/// It also carries the other Dana row the review asked about: "Sync pump data"
/// (`DanaKitSettingsView.swift:258`, the `Button` calling `viewModel.syncData()`)
/// in its idle and syncing states - the row is disabled while `isSyncing`, and
/// the spinner replaces nothing, it sits at the trailing edge.
///
/// Medtrum and Omnipod put the same idea in their settings screens; the review
/// question is whether the grid cell is worth sharing while the actions,
/// icons and warning colours stay per kit.
struct ActionCardsSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("Dana pumpManagementActionCard - normal") {
                LazyVGrid(columns: columns, spacing: 12) {
                    card(title: "Suspend Delivery", systemImage: "pause.circle.fill", iconColor: guidanceColors.warning)
                    card(title: "Stop Temp Basal", systemImage: "xmark.circle.fill", iconColor: .accentColor)
                }
            }

            section("Dana pumpManagementActionCard - disabled") {
                LazyVGrid(columns: columns, spacing: 12) {
                    card(
                        title: "Set manual temp basal",
                        systemImage: "plus.circle.fill",
                        iconColor: .accentColor,
                        disabled: true
                    )
                    card(title: "Resume Delivery", systemImage: "play.circle.fill", iconColor: .accentColor)
                }
            }

            section("Dana 'Sync pump data' row - idle, then syncing (disabled)") {
                VStack(spacing: 0) {
                    syncRow(syncing: false)
                    Divider().padding(.leading, 16)
                    syncRow(syncing: true)
                }
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    /// Dana's settings row: label, spacer, spinner while `isSyncing`. The row is
    /// disabled while syncing, exactly as in `DanaKitSettingsView`.
    private func syncRow(syncing: Bool) -> some View {
        Button(action: {}) {
            HStack {
                Text("Sync pump data", comment: "DanaKit sync pump")
                Spacer()
                if syncing {
                    ActivityIndicator(isAnimating: .constant(true), style: .medium)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(syncing)
    }

    private func card(
        title: String,
        systemImage: String,
        iconColor: Color,
        disabled: Bool = false
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 28))
                .foregroundColor(iconColor)

            Text(verbatim: title)
                .font(.footnote.weight(.medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .opacity(disabled ? 0.4 : 1.0)
        .contentShape(Rectangle())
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
