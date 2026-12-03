import SnapshotTesting
import SwiftUI
@testable import Trio
import XCTest

/// The snapshot gate for the TesseraUI demo surface in App Diagnostics.
///
/// The subject is `TesseraDemoContent`: what the demo screen scrolls, which is
/// the real `DeviceStatusSection` three times over, with SyaiKit-shaped data and
/// SyaiKit's own artwork. The screen itself is a `ScrollView`, which is greedy
/// in height, so snapshotting it would capture only the first viewport; the
/// content is the whole picture. A change that breaks the composite - a moved
/// row, a lost slot, artwork that stops loading - changes it, so the demo cannot
/// rot silently.
///
/// The renderer is `GallerySnapshot`'s: the same pinned locale, calendar,
/// timezone, colour scheme, content size category, 2x scale and animations off.
/// The comparison is the gallery's pixel comparison at the `artwork` tier, which
/// is the tier the harness reserves for a subject that includes a kit's compiled
/// artwork: `actool` output moves a few dozen edge pixels between compiles, so a
/// byte- or strict-tier comparison of the illustration would fail for a reason
/// that is not the UI. `GalleryRegistry` cannot carry this candidate - the demo
/// is not a gallery specimen - so the tier is declared here, with the same
/// budget the harness documents (40 levels, 0.1% of pixels).
///
/// References live in `TrioTests/__Snapshots__/tessera-demo-screen.<style>.png`
/// and are written by `record: .missing` on the first run.
@MainActor final class AppGrowthTests: XCTestCase {
    func testTesseraDemoScreenRenders() {
        for style in GallerySnapshot.Style.allCases {
            assertArtworkScreen(TesseraDemoContent(), named: "tessera-demo-screen", style: style)
        }
    }

    /// Render one screen at the pinned device size and compare it with
    /// `__Snapshots__/<name>.<style>.png`, recording the reference when it does
    /// not exist yet.
    private func assertArtworkScreen<Content: View>(
        _ content: Content,
        named name: String,
        style: GallerySnapshot.Style,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let controller = UIHostingController(
            rootView: GallerySnapshot.pinned(content, style: style)
        )
        controller.overrideUserInterfaceStyle = style.userInterfaceStyle
        controller.view.backgroundColor = .clear
        controller.view.isOpaque = false

        // Measure with the traits the render will use: an off-window controller
        // otherwise measures at scale 1 and no size class.
        controller.view.traitOverrides.userInterfaceStyle = style.userInterfaceStyle
        controller.view.traitOverrides.displayScale = GallerySnapshot.scale
        controller.view.traitOverrides.horizontalSizeClass = .compact
        controller.view.traitOverrides.verticalSizeClass = .regular
        controller.view.traitOverrides.preferredContentSizeCategory = .large

        let fitted = controller.sizeThatFits(
            in: CGSize(
                width: GallerySnapshot.screenSize.width,
                height: UIView.layoutFittingExpandedSize.height
            )
        )
        let height = max(1, ceil(fitted.height) + GallerySnapshot.measurementSlack)

        let snapshotsDirectory = URL(fileURLWithPath: "\(file)")
            .deletingLastPathComponent()
            .appendingPathComponent("__Snapshots__", isDirectory: true)
            .path

        UIView.setAnimationsEnabled(false)
        defer { UIView.setAnimationsEnabled(true) }

        let failure = verifySnapshot(
            of: controller,
            as: artworkStrategy(
                size: CGSize(width: GallerySnapshot.screenSize.width, height: height),
                traits: style.traits
            ),
            named: style.rawValue,
            record: .missing,
            snapshotDirectory: snapshotsDirectory,
            file: file,
            testName: name,
            line: line
        )

        if let failure {
            XCTFail(failure, file: file, line: line)
        }
    }

    /// `GallerySnapshot`'s PNG diffing, at the artwork tier: byte equality is the
    /// fast path, otherwise the gallery's pixel comparison decides.
    private func artworkStrategy(
        size: CGSize,
        traits: UITraitCollection
    ) -> Snapshotting<UIViewController, Data> {
        let imageStrategy: Snapshotting<UIViewController, UIImage> = .image(
            size: size,
            traits: traits
        )
        let tier = GallerySnapshot.Tier.artwork
        return Snapshotting(
            pathExtension: "png",
            diffing: Diffing<Data>.diff(
                toData: { $0 },
                fromData: { $0 },
                diffV2: { reference, new in
                    if reference == new { return nil }
                    guard
                        let message = GallerySnapshot.failureMessage(
                            reference: reference,
                            new: new,
                            tier: tier
                        )
                    else { return nil }
                    return (
                        message,
                        [
                            .data(reference, name: "reference.png"),
                            .data(new, name: "failure.png")
                        ]
                    )
                }
            ),
            asyncSnapshot: { viewController in
                imageStrategy.snapshot(viewController).map { $0.pngData() ?? Data() }
            }
        )
    }
}
