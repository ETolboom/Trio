import LoopKit
import LoopKitUI
import SwiftUI
import Swinject
import TesseraUI

// TEMPORARY SHIM - delete this file when the kits stop importing LoopKitUI.
//
// This is the one place where the app touches both worlds at once: TesseraUI,
// which must never import LoopKit or LoopKitUI, and the LoopKit / LoopKitUI
// types the kits still hand it. Each conformance below maps a LoopKit type onto
// a TesseraUI protocol; every one of them disappears when the kits stop
// importing LoopKitUI, because a kit then injects its own value directly and
// the mapping here is dead code.
//
// It is also the only file in Trio/Sources allowed to `import TesseraUI`. The
// values it builds are injected once, at the app root, so no component call
// site passes them.

// MARK: - Severity

/// LoopKitUI's `GuidanceColors` is TesseraUI's severity palette: the same three
/// roles, carrying the same three colours.
extension GuidanceColors: @retroactive SeverityPalette {
    public func color(for severity: DeviceSeverity) -> Color {
        switch severity {
        case .acceptable:
            return acceptable
        case .warning:
            return warning
        case .critical:
            return critical
        }
    }
}

// MARK: - Glucose

/// TesseraUI's `GlucoseFormatting`, answered by LoopKitUI's
/// `DisplayGlucosePreference`.
///
/// A direct conformance is impossible: `DisplayGlucosePreference` already
/// stores a `unit` of LoopKit's `LoopUnit`, and the protocol requires a `unit`
/// of TesseraUI's `GlucoseUnit`, so the two members collide. This adapter is
/// that conformance, and it forwards to the preference so the app keeps a
/// single formatter and a single unit.
struct DisplayGlucoseFormatting: GlucoseFormatting {
    let preference: DisplayGlucosePreference

    var unit: GlucoseUnit {
        preference.unit == LoopUnit.millimolesPerLiter ? .millimolesPerLiter : .milligramsPerDeciliter
    }

    func string(fromGlucose value: Double) -> String {
        preference.format(LoopQuantity(unit: preference.unit, doubleValue: value))
    }
}

// MARK: - Insulin

/// Presents an `InsulinKind` with LoopKit's own titles and the app's insulin
/// tint. LoopKit has no supporting line, so the kind's own detail is kept.
struct LoopKitInsulinPresentation: InsulinPresentation {
    func title(for insulin: InsulinKind) -> String {
        InsulinType(identifier: insulin.id)?.title ?? insulin.displayName
    }

    func detail(for insulin: InsulinKind) -> String? {
        insulin.detail
    }

    func tint(for _: InsulinKind) -> Color {
        .insulinTintColor
    }
}

/// LoopKit's insulin type presents through the same mapping. The receiver
/// carries no state: LoopKit's copy is keyed by the insulin, not by the case
/// the call is made on.
extension InsulinType: @retroactive InsulinPresentation {
    public func title(for insulin: InsulinKind) -> String {
        LoopKitInsulinPresentation().title(for: insulin)
    }

    public func detail(for insulin: InsulinKind) -> String? {
        LoopKitInsulinPresentation().detail(for: insulin)
    }

    public func tint(for insulin: InsulinKind) -> Color {
        LoopKitInsulinPresentation().tint(for: insulin)
    }
}

// MARK: - Injection

extension View {
    /// Injects TesseraUI's three environment values once, at the app root, so no
    /// component call site passes them.
    func tesseraEnvironment(resolver: Resolver) -> some View {
        modifier(TesseraEnvironment(resolver: resolver))
    }
}

private struct TesseraEnvironment: ViewModifier {
    let settings: TrioSettings

    @Environment(\.guidanceColors) private var guidanceColors

    init(resolver: Resolver) {
        settings = resolver.resolve(SettingsManager.self)?.settings ?? TrioSettings()
    }

    func body(content: Content) -> some View {
        content
            .environment(\.severityPalette, guidanceColors)
            .environment(
                \.glucoseFormatting,
                DisplayGlucoseFormatting(
                    preference: DisplayGlucosePreference(displayGlucoseUnit: settings.units.loopUnit)
                )
            )
            .environment(\.insulinPresentation, LoopKitInsulinPresentation())
    }
}

private extension GlucoseUnits {
    /// The app's glucose unit, as LoopKit names it.
    var loopUnit: LoopUnit {
        self == .mgdL ? .milligramsPerDeciliter : .millimolesPerLiter
    }
}
