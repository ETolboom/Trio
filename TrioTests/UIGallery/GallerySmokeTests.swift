import SwiftUI
import XCTest

@testable import G7SensorKitUI

/// GALLERY: lifecycle-bar
///
/// Source: `G7SensorKit/G7SensorKitUI/Views/G7LifecycleBar.swift` (G7LifecycleBar)
///
/// Tier: A - renders the kit's own view via `@testable import`.
///
/// The smoke specimen: it proves the harness end to end (SPM dependency,
/// framework links, pinned render, committed references) before the other
/// candidates land. Provenance lives in this doc comment, not in a `//` file
/// header, because the Swiftformat build phase strips file headers.
@MainActor final class GallerySmokeTests: XCTestCase {
    /// The bar at three fixed points of a session: early, mid, complete.
    private var lifecycleBars: some View {
        VStack(alignment: .leading, spacing: 12) {
            G7LifecycleBar(progress: 0.18, color: .green)
            G7LifecycleBar(progress: 0.62, color: .orange)
            G7LifecycleBar(progress: 1.0, color: .red)
        }
    }

    func testLifecycleBar() {
        for style in GallerySnapshot.Style.allCases {
            GallerySnapshot.assertFragment(
                lifecycleBars,
                candidate: "lifecycle-bar",
                style: style
            )
        }
    }
}
