import SwiftUI

@testable import OmnipodKit

/// GALLERY: error-summary
///
/// Source: `OmnipodKit/OmnipodKit/PumpManagerUI/Views/DesignElements/ErrorView.swift`
/// (ErrorView, ErrorView.ErrorCriticality).
///
/// Tier: A - the kit's own view via `@testable import`. The two fixed errors are
/// the only thing this file adds; the layout, the triangle, the bold description
/// and the footnote recovery text are all Omnipod's.
///
/// Dana and Medtrum inline the same triangle-plus-text pattern instead of
/// reusing a type, which is why this one is a candidate.
struct ErrorSummarySpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section("ErrorView - normal") {
                ErrorView(
                    GalleryError(
                        errorDescription: "Could not reach the Pod.",
                        recoverySuggestion: "Move the phone closer to the Pod and try again."
                    ),
                    errorClass: .normal
                )
            }

            section("ErrorView - critical") {
                ErrorView(
                    GalleryError(
                        errorDescription: "The Pod has expired and is no longer delivering insulin.",
                        recoverySuggestion: "Deactivate the Pod and start a new one. Check for missed insulin while the Pod was offline."
                    ),
                    errorClass: .critical
                )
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

/// A fixed `LocalizedError`; nothing here depends on the clock or the locale.
private struct GalleryError: LocalizedError {
    let errorDescription: String?
    let recoverySuggestion: String?
}
