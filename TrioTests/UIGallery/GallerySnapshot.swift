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
/// Comparison is a pixel comparison, not a byte comparison. Byte equality was
/// the wrong gate: PNG bytes are not a stable function of the view across
/// checkouts and simulator runtimes, so a reference and a fresh render of the
/// same view can differ in a handful of antialiased pixels while staying
/// visually identical. Measuring the encoder is not measuring the UI. A run
/// passes when
///
///   * the PNG bytes are identical (the fast path), or
///   * both PNGs decode to 8-bit sRGB bitmaps of the same size and the
///     comparison is within the candidate's declared tier.
///
/// There are two tiers. `strict` allows 4 levels of channel difference and
/// 0.05% of pixels; it is the Phase 2c port gate and applies to everything that
/// renders only TesseraUI's own primitives. `artwork` allows 40 levels and 0.1%
/// and applies ONLY to specimens whose subject is a kit's compiled artwork,
/// declared per candidate in `GalleryRegistry` with a reason: `actool` output
/// varies per compile, so no reference recorded from one compile can be pinned
/// against another. An artwork specimen is evidence-only and never gates a
/// port; green means the arrangement is unchanged, not that no pixel moved.
///
/// A failure names the tier it applied and reports the differing pixel count,
/// the percentage and the maximum channel delta, so a real regression is
/// diagnosable rather than a byte offset.
///
/// Snapshot mismatches are reported through XCTest assertions, which is why the
/// gallery tests are `XCTestCase` and not Swift Testing (Swift Testing swallows
/// them). This is a deliberate, documented exception to the rest of TrioTests.
///
/// Reference PNGs are committed under `TrioTests/UIGallery/__Snapshots__/` as
/// `<candidate-id>.<light|dark>.png`, written by `record: .missing` on the first
/// run and compared with the tolerance above afterwards.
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

    // MARK: Tolerance

    /// The two comparison tiers. A tier is declared per candidate in
    /// `GalleryRegistry` with a reason; it is never inferred from an id or a
    /// filename.
    ///
    /// `strict` is the Phase 2c port gate: 4 levels and 0.05% of pixels.
    /// Everything that renders only TesseraUI's own primitives is strict.
    ///
    /// `artwork` is for a specimen whose subject is a kit's compiled artwork.
    /// `actool` output varies per compile, so the same view from the same
    /// source can move ~66 pixels by up to 31 levels in a 145x270 box on an
    /// illustration edge (measured across two derived-data paths). The wider
    /// budget contains that pipeline variance without letting an arrangement
    /// change through; an artwork specimen is evidence-only and never gates a
    /// port.
    enum Tier: String, CaseIterable {
        case strict
        case artwork

        /// The most any single channel of a pixel may differ, in 8-bit levels.
        /// Antialiasing and colour-profile rounding move a handful of edge
        /// pixels by a level or two; a visible change moves them much further.
        var maxChannelDelta: Int {
            switch self {
            case .strict: return 4
            case .artwork: return 40
            }
        }

        /// The most pixels that may differ at all, as a fraction of the image.
        /// Strict's 0.05% of a 786 x 5906 render is about 2300 pixels: enough
        /// for an antialiased edge, far too few for a moved control. Artwork's
        /// 0.1% is about 4600 pixels, still far below an arrangement change.
        var maxDifferingFraction: Double {
            switch self {
            case .strict: return 0.0005
            case .artwork: return 0.001
            }
        }
    }

    /// What a pixel comparison found, and whether it is within a tier.
    struct PixelComparison {
        let pixelCount: Int
        let differingPixels: Int
        let maxChannelDelta: Int

        var differingFraction: Double {
            pixelCount == 0 ? 0 : Double(differingPixels) / Double(pixelCount)
        }

        func isWithinTolerance(for tier: Tier) -> Bool {
            maxChannelDelta <= tier.maxChannelDelta
                && differingFraction <= tier.maxDifferingFraction
        }
    }

    enum ComparisonError: Error, CustomStringConvertible {
        case undecodable(String)
        case dimensionMismatch(reference: String, new: String)

        var description: String {
            switch self {
            case let .undecodable(which):
                return "the \(which) could not be decoded as an 8-bit sRGB bitmap"
            case let .dimensionMismatch(reference, new):
                return "the snapshot is \(new) but the reference is \(reference)"
            }
        }
    }

    /// A decoded PNG: width, height, and RGBA bytes at 8 bits per component in
    /// sRGB, four bytes per pixel.
    private struct Bitmap {
        let width: Int
        let height: Int
        let bytes: [UInt8]
    }

    /// Decode a PNG to 8-bit sRGB RGBA, the same way for the reference and the
    /// new render, so the comparison never sees two different colour spaces.
    private static func bitmap(from data: Data) -> Bitmap? {
        guard let image = UIImage(data: data), let cgImage = image.cgImage else { return nil }
        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0 else { return nil }
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: bytesPerRow,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                )
            else { return false }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        return Bitmap(width: width, height: height, bytes: bytes)
    }

    /// Compare two PNGs pixel by pixel. Throws when either cannot be decoded or
    /// the dimensions differ; otherwise returns the counts the tolerance is
    /// judged on.
    static func compare(_ referenceData: Data, _ newData: Data) throws -> PixelComparison {
        guard let reference = bitmap(from: referenceData) else {
            throw ComparisonError.undecodable("reference")
        }
        guard let new = bitmap(from: newData) else {
            throw ComparisonError.undecodable("newly-taken snapshot")
        }
        guard reference.width == new.width, reference.height == new.height else {
            throw ComparisonError.dimensionMismatch(
                reference: "\(reference.width)x\(reference.height)",
                new: "\(new.width)x\(new.height)"
            )
        }

        var differingPixels = 0
        var maxChannelDelta = 0
        for index in stride(from: 0, to: reference.bytes.count, by: 4) {
            let delta = max(
                abs(Int(reference.bytes[index]) - Int(new.bytes[index])),
                abs(Int(reference.bytes[index + 1]) - Int(new.bytes[index + 1])),
                abs(Int(reference.bytes[index + 2]) - Int(new.bytes[index + 2])),
                abs(Int(reference.bytes[index + 3]) - Int(new.bytes[index + 3]))
            )
            if delta > 0 {
                differingPixels += 1
                maxChannelDelta = max(maxChannelDelta, delta)
            }
        }

        return PixelComparison(
            pixelCount: reference.width * reference.height,
            differingPixels: differingPixels,
            maxChannelDelta: maxChannelDelta
        )
    }

    /// The failure text: the tier that was applied, the differing pixel count,
    /// the percentage and the maximum channel delta, next to the tier's budget.
    static func failureMessage(for comparison: PixelComparison, tier: Tier) -> String {
        String(
            format: "Snapshot differs on the %@ tier: %d of %d pixels (%.4f%%) differ, "
                + "maximum channel delta %d; the %@ tier allows %d levels and %.2f%% of pixels.",
            tier.rawValue,
            comparison.differingPixels,
            comparison.pixelCount,
            comparison.differingFraction * 100,
            comparison.maxChannelDelta,
            tier.rawValue,
            tier.maxChannelDelta,
            tier.maxDifferingFraction * 100
        )
    }

    /// `nil` when the two PNGs are identical or within `tier`, otherwise the
    /// failure text. This is the comparison the tests and the diffing both use.
    static func failureMessage(reference: Data, new: Data, tier: Tier) -> String? {
        if reference == new { return nil }
        do {
            let comparison = try compare(reference, new)
            return comparison.isWithinTolerance(for: tier)
                ? nil
                : failureMessage(for: comparison, tier: tier)
        } catch {
            return "Snapshot comparison failed on the \(tier.rawValue) tier: \(error)"
        }
    }

    /// The `SnapshotTesting` failure payload: the message plus the reference and
    /// the new render, so a failure can be inspected without hunting for files.
    private static func evaluation(
        _ reference: Data,
        _ new: Data,
        tier: Tier
    ) -> (String, [DiffAttachment])? {
        guard let message = failureMessage(reference: reference, new: new, tier: tier) else {
            return nil
        }
        return (
            message,
            [
                .data(reference, name: "reference.png"),
                .data(new, name: "failure.png")
            ]
        )
    }

    /// Byte equality is the fast path; anything else is decoded and compared as
    /// pixels under the candidate's declared tier. The diffing works on `Data`,
    /// so the reference bytes are the ones on disk, not a re-encoded copy.
    private static func pngDiffing(for tier: Tier) -> Diffing<Data> {
        Diffing<Data>.diff(
            toData: { $0 },
            fromData: { $0 },
            diffV2: { reference, new in
                if reference == new { return nil }
                return evaluation(reference, new, tier: tier)
            }
        )
    }

    private static func strategy(
        size: CGSize,
        traits: UITraitCollection,
        tier: Tier
    ) -> Snapshotting<UIViewController, Data> {
        let imageStrategy: Snapshotting<UIViewController, UIImage> = .image(
            size: size,
            traits: traits
        )
        return Snapshotting(
            pathExtension: "png",
            diffing: pngDiffing(for: tier),
            asyncSnapshot: { viewController in
                imageStrategy.snapshot(viewController).map { $0.pngData() ?? Data() }
            }
        )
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
    ///
    /// The comparison tier is declared on the registry candidate: `strict`
    /// unless it declares `artwork` with a reason. Identical bytes pass;
    /// otherwise the candidate's tier budget applies. An artwork specimen is
    /// evidence-only and never gates a port.
    static func assertFragment<Content: View>(
        _ content: Content,
        candidate id: String,
        style: Style,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let tier = GalleryRegistry.candidate(id)
            .flatMap { Tier(rawValue: $0.comparisonTier) } ?? .strict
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
            of: controller,
            as: strategy(
                size: CGSize(width: screenSize.width, height: height),
                traits: style.traits,
                tier: tier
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
