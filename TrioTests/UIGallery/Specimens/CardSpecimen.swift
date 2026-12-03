import SwiftUI

@testable import OmnipodKit

/// GALLERY: card
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/DesignElements/RoundedCard.swift`
/// (RoundedCard, RoundedCardTitle, RoundedCardValueRow, RoundedCardFooter) and
/// `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift` (`cardBackground`,
/// a private `View` extension).
///
/// Tier: A for Omnipod - the kit's own `RoundedCard` with a title, a value row
/// and a footer, in a grouped background. B for Syai: `cardBackground()` is
/// private, so its 16pt continuous corner on the grouped secondary background
/// is reproduced with the same label/value content.
///
/// The two disagree on the numbers (Omnipod 8pt with 16pt insets on a regular
/// width, Syai 16pt with no insets), which is exactly what the review needs to
/// see before deciding whether the card is shared and the radii become tokens.
struct CardSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("Omnipod RoundedCard - Tier A") {
                RoundedCard(
                    title: "Scheduled Reminder",
                    footer: "You can change the alerts for the current Pod in the Notification Settings."
                ) {
                    RoundedCardValueRow(label: "Time", value: "22:00", disclosure: true)
                }
            }

            section("Syai cardBackground - Tier B (reproduced)") {
                VStack(alignment: .leading, spacing: 12) {
                    Text(verbatim: "Scheduled Reminder")
                        .font(.headline)
                        .foregroundColor(.primary)
                    HStack {
                        Text(verbatim: "Time")
                        Spacer()
                        Text(verbatim: "22:00")
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .imageScale(.small)
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .opacity(0.5)
                    }
                    Text(verbatim: "You can change the alerts for the current Pod in the Notification Settings.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .cardBackground()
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

/// Syai's private `cardBackground()`.
private extension View {
    func cardBackground() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
