import LoopKit
import LoopKitUI
import SwiftUI
import Swinject
import TesseraUI
import UIKit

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

/// LoopKitUI's `GuidanceColors` is TesseraUI's severity palette for its three
/// roles. `GuidanceColors` has no neutral or positive role, so those two take
/// the colours the kits used directly: secondary and green.
extension GuidanceColors: @retroactive SeverityPalette {
    public func color(for severity: DeviceSeverity) -> Color {
        switch severity {
        case .neutral:
            return .secondary
        case .positive:
            return .green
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

// MARK: - Demo surface

// Everything below renders TesseraUI's real components with SyaiKit-shaped data,
// for the diagnostics screen (`TesseraDemoScreen`). It is a demo, not a feature:
// it is deleted when the kits adopt the components in place. It lives in this
// file because this file is the only TesseraUI importer while the shim is in
// place, and the shim's gate counts importers.

/// SyaiKit's own device artwork, and the fallback the composite requires.
enum SyaiDeviceArtwork {
    /// The sensor illustration from SyaiKitUI's bundle - the same asset Trio's
    /// device catalog shows for the Syai Ultra sensor, found the same way.
    static var artwork: Image {
        guard
            let bundle = Bundle(identifier: "org.loopkit.SyaiKitUI"),
            let image = UIImage(named: "sensor", in: bundle, compatibleWith: nil)
        else { return fallback }
        return Image(uiImage: image)
    }

    /// The required fallback. A symbol, so it resolves in every build.
    static var fallback: Image {
        Image(systemName: "dot.radiowaves.left.and.right")
    }
}

/// Three real `DeviceStatusSection`s: every slot filled, the destructive slot,
/// and no slots at all. The third one also passes the fallback as `deviceImage`,
/// which is what a kit whose bundle lacks the artwork does - the required
/// artwork rule, exercised rather than described.
struct DeviceStatusSectionGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            specimen("Healthy sensor, every slot filled") {
                DeviceStatusSection(
                    status: DeviceStatus(
                        vital: .neutral,
                        severity: .acceptable,
                        icon: "checkmark.circle.fill",
                        title: String(localized: "Sensor OK", comment: "Syai status: sensor ok"),
                        message: String(
                            localized: "Your sensor is functioning normally.",
                            comment: "Syai status: sensor ok message"
                        )
                    ),
                    deviceImage: SyaiDeviceArtwork.artwork,
                    deviceFallback: SyaiDeviceArtwork.fallback,
                    lifecycle: DeviceSlot {
                        SessionLifecycleRow(
                            caption: String(localized: "Sensor expires in:", comment: "Syai lifecycle caption"),
                            value: "9",
                            unit: String(localized: "days", comment: "Syai lifecycle unit"),
                            detail: String(localized: "3 hrs", comment: "Syai lifecycle detail"),
                            progress: 0.72
                        )
                    },
                    notices: [
                        DeviceNotice(
                            id: "official-app",
                            kind: .warning,
                            title: String(localized: "Close the Syai App", comment: "Syai notice: official app"),
                            message: String(
                                localized: "Trio can't reach this sensor yet. It can only talk to one app at a time, so force-quit the official Syai app to let Trio connect.",
                                comment: "Syai notice: official app message"
                            )
                        )
                    ]
                )
            }

            specimen("Expired sensor, the destructive slot") {
                DeviceStatusSection(
                    status: DeviceStatus(
                        vital: .expired,
                        severity: .critical,
                        icon: "exclamationmark.triangle.fill",
                        title: String(localized: "Sensor Expired", comment: "Syai status: sensor expired"),
                        message: String(
                            localized: "Your sensor has expired. Start a new one as soon as possible.",
                            comment: "Syai status: sensor expired message"
                        )
                    ),
                    deviceImage: SyaiDeviceArtwork.artwork,
                    deviceFallback: SyaiDeviceArtwork.fallback,
                    lifecycle: DeviceSlot {
                        SessionLifecycleRow(
                            caption: String(localized: "Session ended:", comment: "Syai lifecycle caption"),
                            value: "2",
                            unit: String(localized: "hrs", comment: "Syai lifecycle unit"),
                            detail: String(localized: "ago", comment: "Syai lifecycle detail"),
                            progress: 0
                        )
                    },
                    endAction: {},
                    endActionTitle: String(localized: "End Sensor", comment: "Syai end sensor action")
                )
            }

            specimen("No slots, and a kit with no artwork") {
                DeviceStatusSection(
                    status: DeviceStatus(
                        vital: .neutral,
                        severity: .acceptable,
                        icon: "plus.circle",
                        title: String(localized: "No Sensor", comment: "Syai status: no sensor"),
                        message: String(
                            localized: "Pair a new sensor to start receiving readings.",
                            comment: "Syai status: no sensor message"
                        )
                    ),
                    deviceImage: SyaiDeviceArtwork.fallback,
                    deviceFallback: SyaiDeviceArtwork.fallback
                )
            }
        }
    }

    private func specimen(_ caption: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: caption)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }
}

/// The lifecycle slot's content: the caption, the big number and its unit, and
/// the session's progress. Syai's own shape, reduced to the one row.
private struct SessionLifecycleRow: View {
    let caption: String
    let value: String
    let unit: String
    let detail: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(verbatim: caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text(verbatim: value)
                    .font(.title)
                    .fontWeight(.heavy)
                Text(verbatim: unit)
                    .foregroundStyle(.secondary)
                Text(verbatim: detail)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: progress)
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
    }
}
