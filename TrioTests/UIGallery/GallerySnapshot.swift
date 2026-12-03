import LoopKitUI
import SnapshotTesting
import SwiftUI
import UIKit
import XCTest

/// The one snapshot harness for the Phase 1 render gallery.
///
/// A PNG here is a function of the view and its fixed data only: device size,
/// scale, interface style, locale, timezone and calendar are pinned, animations
/// are off, and nothing reads the clock. A specimen takes explicit dates and
/// values; no specimen may read the clock.
///
/// Fragments render at 343pt inside the grouped-list background, centred in the
/// 393pt screen, so they look like they do in a settings list instead of
/// floating on white.
///
/// Snapshot mismatches are reported through XCTest assertions, which is why the
/// gallery tests are `XCTestCase` and not Swift Testing (Swift Testing swallows
/// them). This is a deliberate, documented exception to the rest of TrioTests.
///
/// Reference PNGs are committed under `TrioTests/UIGallery/__Snapshots__/` as
/// `<candidate-id>.<light|dark>.png`, written by `record: .missing` on the first
/// run and compared byte-for-byte afterwards.
@MainActor enum GallerySnapshot {
    // MARK: Device

    /// iPhone 18 Pro: 393 x 852 pt, rendered at 2x (786 x 1704 px).
    static let screenSize = CGSize(width: 393, height: 852)
    static let scale: CGFloat = 2

    /// Fragment content width: 393pt screen minus the grouped-list inset.
    static let contentWidth: CGFloat = 343

    /// One body line of slack on top of the measured height. `sizeThatFits`
    /// can report a height one line short of what the render needs, and a Text
    /// truncates to the height it is given, so without the slack the last line
    /// of a long message ends in an ellipsis. The cost is 24pt of background.
    static let measurementSlack: CGFloat = 24

    // MARK: Fixed locale and calendar

    /// The host app's name, as the kits read it from `\.appName`. LoopKitUI
    /// defaults it to "Loop", which is wrong in a Trio gallery.
    static let appName = "Trio"

    static let locale = Locale(identifier: "en_US")
    static let timeZone = TimeZone(identifier: "UTC")!

    /// Gregorian, pinned to the locale and timezone above so a rendered date
    /// cannot depend on the machine or on the scheme's TZ=Europe/Berlin.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = timeZone
        return calendar
    }

    // MARK: Style

    enum Style: String, CaseIterable {
        case light
        case dark

        var userInterfaceStyle: UIUserInterfaceStyle {
            switch self {
            case .light: return .light
            case .dark: return .dark
            }
        }

        var colorScheme: ColorScheme {
            switch self {
            case .light: return .light
            case .dark: return .dark
            }
        }

        /// The trait collection the renderer sees: interface style, 2x scale,
        /// compact width, and a fixed content size category.
        var traits: UITraitCollection {
            UITraitCollection(traitsFrom: [
                UITraitCollection(userInterfaceStyle: userInterfaceStyle),
                UITraitCollection(displayScale: GallerySnapshot.scale),
                UITraitCollection(horizontalSizeClass: .compact),
                UITraitCollection(verticalSizeClass: .regular),
                UITraitCollection(preferredContentSizeCategory: .large)
            ])
        }
    }

    // MARK: Fragments

    /// A fragment: 343pt of content on the grouped-list background, centred in
    /// the screen, the way a row or card looks inside a settings list.
    struct Fragment<Content: View>: View {
        let content: Content

        var body: some View {
            content
                .frame(width: GallerySnapshot.contentWidth, alignment: .leading)
                .padding(.vertical, 12)
                .frame(width: GallerySnapshot.screenSize.width, alignment: .center)
                .background(Color(uiColor: .systemGroupedBackground))
        }
    }

    /// Pins the environment a view renders in. Colour scheme is set both here
    /// and through the trait collection, so SwiftUI-only and UIKit-backed
    /// subviews agree.
    static func pinned<Content: View>(_ content: Content, style: Style) -> some View {
        content
            .environment(\.appName, appName)
            .environment(\.locale, locale)
            .environment(\.calendar, calendar)
            .environment(\.timeZone, timeZone)
            .environment(\.colorScheme, style.colorScheme)
            .environment(\.dynamicTypeSize, .large)
            .transaction { transaction in
                transaction.animation = nil
            }
    }

    // MARK: Assert

    /// Renders one candidate in one style and compares it with
    /// `__Snapshots__/<candidate>.<style>.png`, recording the reference only
    /// when it does not exist yet.
    ///
    /// Call it once per style from an XCTestCase:
    ///
    ///     for style in GallerySnapshot.Style.allCases {
    ///         GallerySnapshot.assertFragment(view, candidate: "lifecycle-bar", style: style)
    ///     }
    static func assertFragment<Content: View>(
        _ content: Content,
        candidate id: String,
        style: Style,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let controller = UIHostingController(rootView: pinned(Fragment(content: content), style: style))
        controller.overrideUserInterfaceStyle = style.userInterfaceStyle
        controller.view.backgroundColor = .clear
        controller.view.isOpaque = false

        // Measure with the same traits the render will use. An off-window
        // controller otherwise measures at scale 1 with no size class, and a
        // paragraph that fits at one scale can need another line at 2x; the
        // render then truncates it to the shorter measured height.
        controller.view.traitOverrides.userInterfaceStyle = style.userInterfaceStyle
        controller.view.traitOverrides.displayScale = scale
        controller.view.traitOverrides.horizontalSizeClass = .compact
        controller.view.traitOverrides.verticalSizeClass = .regular
        controller.view.traitOverrides.preferredContentSizeCategory = .large

        // The fragment decides its own height; the width is the pinned screen.
        // Measure against an expanded height, not the compressed one: compressed
        // asks for the smallest size that fits, which for text means one
        // truncated line per message, and the render then keeps that truncation.
        let fitted = controller.sizeThatFits(
            in: CGSize(width: screenSize.width, height: UIView.layoutFittingExpandedSize.height)
        )
        let height = max(1, ceil(fitted.height) + measurementSlack)

        let snapshotsDirectory = URL(fileURLWithPath: "\(file)")
            .deletingLastPathComponent()
            .appendingPathComponent("__Snapshots__", isDirectory: true)
            .path

        UIView.setAnimationsEnabled(false)
        defer { UIView.setAnimationsEnabled(true) }

        // testName becomes the file's first component: passing the candidate id
        // gives exactly <candidate-id>.<light|dark>.png, not a test-name prefix.
        let failure = verifySnapshot(
            of: controller as UIViewController,
            as: .image(
                size: CGSize(width: screenSize.width, height: height),
                traits: style.traits
            ),
            named: style.rawValue,
            record: .missing,
            snapshotDirectory: snapshotsDirectory,
            file: file,
            testName: id,
            line: line
        )

        if let failure {
            XCTFail(failure, file: file, line: line)
        }
    }
}
