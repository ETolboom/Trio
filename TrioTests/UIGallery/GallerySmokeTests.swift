import XCTest

/// The harness smoke test.
///
/// It used to render `G7LifecycleBar` itself, as the first proof that the SPM
/// dependency, the framework links and the pinned renderer worked. Now that
/// `GalleryIndexTests` renders every registered specimen - including
/// `lifecycle-bar`, which is the same view - this file only checks the harness
/// itself, so the two never write the same reference file.
///
/// Kept (rather than deleted) because the harness unit's accept gate names this
/// class and is re-run when the lane lands.
@MainActor final class GallerySmokeTests: XCTestCase {
    func testHarnessIsPinned() {
        XCTAssertEqual(GallerySnapshot.screenSize, CGSize(width: 393, height: 852))
        XCTAssertEqual(GallerySnapshot.scale, 2)
        XCTAssertEqual(GallerySnapshot.contentWidth, 343)
        XCTAssertEqual(GallerySnapshot.locale.identifier, "en_US")
        XCTAssertEqual(GallerySnapshot.timeZone.secondsFromGMT(), 0)
        XCTAssertEqual(GallerySnapshot.calendar.identifier, .gregorian)
        XCTAssertEqual(GallerySnapshot.Style.allCases, [.light, .dark])
    }

    func testLifecycleBarIsRegistered() {
        let specimen = GalleryRegistry.specimens.first { $0.id == "lifecycle-bar" }
        XCTAssertNotNil(specimen, "lifecycle-bar is not registered")
        XCTAssertEqual(specimen?.tier, .a)
        XCTAssertNotNil(GalleryRegistry.candidate("lifecycle-bar"))
    }
}
