import XCTest

/// Renders every registered specimen, light and dark.
///
/// `XCTestCase`, not Swift Testing: snapshot mismatches are XCTest assertions and
/// Swift Testing swallows them. Each candidate writes
/// `__Snapshots__/<candidate-id>.<light|dark>.png` with `record: .missing`, so a
/// first run records and later runs compare.
///
/// The index generation (index.html) lands on top of this in the last unit; it
/// reads the same registry.
@MainActor final class GalleryIndexTests: XCTestCase {
    func testEveryRegisteredSpecimen() {
        XCTAssertFalse(GalleryRegistry.specimens.isEmpty, "no specimens registered")

        for specimen in GalleryRegistry.specimens {
            XCTAssertNotNil(
                GalleryRegistry.candidate(specimen.id),
                "specimen \(specimen.id) is not in the inventory"
            )
            for style in GallerySnapshot.Style.allCases {
                GallerySnapshot.assertFragment(
                    specimen.makeView(),
                    candidate: specimen.id,
                    style: style
                )
            }
        }
    }
}
