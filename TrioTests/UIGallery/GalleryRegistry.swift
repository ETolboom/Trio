import Foundation

enum GalleryTier: String, CaseIterable {
    case a = "A"
    case b = "B"

    var meaning: String {
        switch self {
        case .a:
            return "renders the kit's own view"
        case .b:
            return "a wrapper that recomposes a private helper"
        }
    }
}

/// One LoopKit/LoopKitUI symbol a candidate leans on, and the module that
/// owns it. This is the porting surface: every row is something the future
/// kit has to replace or vendor with attribution.
struct GalleryLoopKitSymbol: Hashable {
    let name: String
    /// LoopKit or LoopKitUI.
    let module: String
}

/// A cited source file, plus the symbol in it this candidate is anchored to.
struct GallerySource: Hashable {
    /// Repo-relative path, as scanned by tools/port_manifest.py.
    let path: String
    let symbol: String
}

struct GalleryCandidate: Identifiable {
    let id: String
    let title: String
    let tier: GalleryTier
    /// One sentence: what it is and where the duplication is.
    let whatItIs: String
    /// The genericized form, as a signature sketch.
    let apiSketch: String
    /// What stays kit-specific after genericizing.
    let kitSpecific: String
    /// Rough cost of shedding the LoopKit symbols below.
    let portCost: String
    /// The human's review verdict: adopt, adopt-with-changes, keep-local,
    /// merge, split or drop. tools/verdicts.py rejects anything else.
    let verdict: String
    /// The component Phase 2 builds. For a merge, the component it collapses
    /// into; for a split, the expanded names separated by a plus sign; empty
    /// for a drop.
    let proposedName: String
    /// The human's review note, verbatim. Empty when the review gave none.
    let verdictNote: String
    /// The kit whose implementation won, when a specific one did.
    let variant: String
    let sources: [GallerySource]
    let loopKitSymbols: [GalleryLoopKitSymbol]
    /// `component` for a Phase 1 entry, `composite` for a Phase 2a composition.
    /// The 15-component contract is derived from components only, so a
    /// composite can be `pending` without touching the reviewed list.
    var kind: String = "component"
    /// The Phase 2a area a composite belongs to: status, manage, onboarding or
    /// account. Empty for a component.
    var area: String = ""
    /// The pieces a composite assembles, in order, separated by a pipe. Empty
    /// for a component; the gallery index renders them as an ordered list.
    var pieces: String = ""
    /// The snapshot comparison tier: `strict` for a specimen that renders only
    /// TesseraUI's own primitives, `artwork` for one whose subject is a kit's
    /// compiled artwork, whose actool output varies per compile. Declared here,
    /// with a reason, never inferred from an id or a filename. GallerySnapshot
    /// reads it through `GalleryRegistry.candidate(id)`.
    var comparisonTier: String = "strict"
    /// Why this candidate is on the artwork tier. Empty for strict.
    var comparisonTierReason: String = ""
    /// `evidence-only` for a specimen that must not gate a port; empty for one
    /// that does. Every artwork specimen is evidence-only.
    var gate: String = ""
}

/// The Phase 1 UI inventory: the 16 approved candidates, as data.
///
/// This type is the single source of truth for the inventory and for the
/// generated gallery index. `tools/port_manifest.py` parses it, scans the
/// cited sources, and writes the port manifest into INVENTORY.md; run
/// `python3 TrioTests/UIGallery/tools/port_manifest.py --check` to verify it
/// has not drifted.
///
/// Two rules keep the scanner able to read this file through swiftformat:
/// keep every field literal inside a `GalleryCandidate(...)` (long string
/// values on one line, no double quotes inside a value), and do not rename the
/// field labels. The scanner's patterns tolerate the formatter wrapping calls
/// across lines.
///
/// The four verdict fields are the review record: `tools/verdicts.py` reads
/// them, asserts every candidate has one, and derives the Phase 2 component
/// list from them. An id is a review key and its snapshots are the evidence
/// for the verdict, so changing a verdict never renames an id and never
/// re-records a snapshot.
///
/// Tier A renders the kit's own view (internal but constructible, reached with
/// `@testable import`). Tier B is a specimen wrapper in the test target that
/// recomposes a private helper or a method inside a larger screen with fixed
/// data, so a wrong-looking render is a wrapper problem, not a verdict on the
/// component.
enum GalleryRegistry {
    /// The inventory entries, in the order the review lists them: the 16
    /// reviewed candidates, except that `scanner`'s `split` verdict was executed
    /// as the two candidates it named (`scanner-discovery`, `scanner-pairing`),
    /// so 17 entries carry 16 decisions and the 15 Phase 2 components.
    static let candidates: [GalleryCandidate] = [
        GalleryCandidate(
            id: "lifecycle-bar",
            title: "Lifecycle bar",
            tier: .a,
            whatItIs: "The 8pt capsule session countdown, written three times: G7LifecycleBar, LibreLoopLifecycleBar, and the Syai sensorLifecycleRow (a 28pt number plus a 4x-scaled ProgressView).",
            apiSketch: "DeviceLifecycleBar(progress:remaining:state:caption:)",
            kitSpecific: "Colour thresholds, the warmup/expired copy, the 28pt number treatment, and the bar geometry stay with the kit or become tokens.",
            portCost: "free - Color, Capsule and ProgressView only",
            verdict: "adopt",
            proposedName: "DeviceLifecycle",
            verdictNote: "",
            variant: "Syai sensorLifecycleRow",
            sources: [
                GallerySource(path: "G7SensorKit/G7SensorKitUI/Views/G7LifecycleBar.swift", symbol: "G7LifecycleBar"),
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift",
                    symbol: "sensorLifecycleRow"
                ),
                GallerySource(path: "LibreLoop/LibreLoopUI/Views/LibreLoopLifecycleBar.swift", symbol: "LibreLoopLifecycleBar")
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "status-row",
            title: "Status row (icon, bold title, message)",
            tier: .b,
            whatItIs: "Icon + heavy title + secondary message, the shape every kit repeats: Syai sensorStatusRow, AccuChek SensorStatusDisplay usage, Medtrum status rows, G7 sensorSection.",
            apiSketch: "DeviceStatusRow(severity:iconName:title:message:)",
            kitSpecific: "The severity vocabulary and the copy per kit stay local; only the three-part layout is shared.",
            portCost: "low - own SeverityColors replaces GuidanceColors",
            verdict: "merge",
            proposedName: "DeviceStatus",
            verdictNote: "merge into status-display",
            variant: "",
            sources: [
                GallerySource(path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift", symbol: "sensorStatusRow"),
                GallerySource(path: "SyaiKit/SyaiKitUI/Models/SyaiSensorStatusDisplay.swift", symbol: "SyaiSensorStatusDisplay"),
                GallerySource(path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingView.swift", symbol: "G7PairingView")
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "GuidanceColors", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "status-display",
            title: "Status display model (severity to icon, colour, title, message)",
            tier: .a,
            whatItIs: "Two hand-rolled enums with the same nine-ish states: SyaiSensorStatusDisplay and the AccuChek SensorStatusDisplay, rendered as one icon/title/message grid across every case.",
            apiSketch: "DeviceStatusDisplay(severity:iconName:title:message:) with a CaseIterable case list",
            kitSpecific: "The case list, the copy, and per-kit affordances such as AccuChek's calibrationDue flag stay local.",
            portCost: "low - the only LoopKitUI dependency is GuidanceColors",
            verdict: "adopt",
            proposedName: "DeviceStatus",
            verdictNote: "the model plus the row; vital and generic for every sensor",
            variant: "",
            sources: [
                GallerySource(path: "SyaiKit/SyaiKitUI/Models/SyaiSensorStatusDisplay.swift", symbol: "SyaiSensorStatusDisplay"),
                GallerySource(path: "AccuChekKit/AccuChekUI/Models/SensorStatusDisplay.swift", symbol: "SensorStatusDisplay")
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "GuidanceColors", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "error-summary",
            title: "Error summary (icon, bold description, footnote recovery)",
            tier: .a,
            whatItIs: "Omnipod DesignElements ErrorView in normal and critical, the only reusable error summary in the tree; Dana and Medtrum inline the same triangle plus text.",
            apiSketch: "DeviceErrorSummary(description:recovery:criticality:)",
            kitSpecific: "The copy, and whether a given error is critical or normal, stays with the kit.",
            portCost: "low - GuidanceColors for the icon colour",
            verdict: "adopt",
            proposedName: "ErrorSummary",
            verdictNote: "",
            variant: "",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/DesignElements/ErrorView.swift",
                    symbol: "ErrorView"
                ),
                GallerySource(path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/InsertCannulaView.swift", symbol: "ErrorView"),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitRefillReservoirCannula.swift",
                    symbol: "DanaKitRefillReservoirCannula"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "GuidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "account-login",
            title: "Account login",
            tier: .b,
            whatItIs: "Card background, icon field rows, keychain toggle, error banner and bottom action button: SyaiLoginView and G7ShareSignInView are two independent takes on the same screen.",
            apiSketch: "DeviceLoginView(credentialFields:keepLoggedIn:errorBanner:primaryAction:)",
            kitSpecific: "Server list, keychain policy copy, and whether sign-in can be skipped stay local.",
            portCost: "low - own button style and spinner",
            verdict: "adopt-with-changes",
            proposedName: "AccountLogin",
            verdictNote: "email and password fields left-aligned not centred",
            variant: "",
            sources: [
                GallerySource(path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift", symbol: "SyaiLoginView"),
                GallerySource(path: "G7SensorKit/G7SensorKitUI/Views/Share/G7ShareSignInView.swift", symbol: "G7ShareSignInView")
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "dismissAction", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "scanner-discovery",
            title: "Discovery list (pick a locally found device)",
            tier: .b,
            whatItIs: "A list of devices found nearby that the user picks from: DanaKitScanView, AccuChek ScanView and Eversense EversenseScanView are the same List, section header and tappable row, with no signal strength on the row and no empty state.",
            apiSketch: "DeviceDiscoveryList(devices:isScanning:connectingTo:emptyState:onSelect:onCancel:)",
            kitSpecific: "Empty-state copy, the connecting spinner's placement, and Dana-RS v3's pincode prompt stay local.",
            portCost: "low - isPresented and dismissAction are small environment shims; ActivityIndicator needs a replacement spinner",
            verdict: "adopt",
            proposedName: "DeviceDiscoveryList",
            verdictNote: "the first is a user choice among locally found devices",
            variant: "",
            sources: [
                GallerySource(path: "DanaKit/DanaKitUI/Views/Onboarding/DanaKitScanView.swift", symbol: "DanaKitScanView"),
                GallerySource(path: "AccuChekKit/AccuChekUI/Views/Onboarding/ScanView.swift", symbol: "ScanView"),
                GallerySource(
                    path: "EversenseKit/EversenseKitUI/Views/Onboarding/EversenseScanView.swift",
                    symbol: "EversenseScanView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "isPresented", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "dismissAction", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "scanner-pairing",
            title: "Pairing run (connect to whatever accepts the code)",
            tier: .b,
            whatItIs: "A run that works through the sensors in range until one accepts the code, and has to show it is still working: G7PairingView with G7SensorHero, plus Syai's applicator QR scanner, which connects to the code it read.",
            apiSketch: "DevicePairingConnect(isWorking:elapsed:status:problem:onRetry:onEditCode:onCancel:)",
            kitSpecific: "The copy per state, the hero art, and what the code identifies (G7 a sensor, Syai a MAC) stay local.",
            portCost: "low - own primary and secondary button style replaces ActionButtonStyle; the elapsed clock stays the kit's",
            verdict: "adopt",
            proposedName: "DevicePairingConnect",
            verdictNote: "the second scans and connects to whatever accepts the code",
            variant: "",
            sources: [
                GallerySource(path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingView.swift", symbol: "G7PairingView"),
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiApplicatorScannerView.swift",
                    symbol: "SyaiApplicatorScannerView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "guide-carousel",
            title: "Guided step carousel",
            tier: .b,
            whatItIs: "Page dots, back/next/done, illustration slot and step counter, reimplemented five times: SyaiSensorPlacementView, G7ApplyStepsView with G7StepFigure, AccuChek SensorPlacementView, Eversense PlacementGuideView, Dana explanation views.",
            apiSketch: "DeviceStepCarousel(steps:step:onBack:onNext:onDone:illustration:)",
            kitSpecific: "Step content, art and the per-kit illustration slot stay local; only the paging chrome and the nav buttons are shared.",
            portCost: "low - own primary button replaces ActionButtonStyle",
            verdict: "adopt",
            proposedName: "GuideCarousel",
            verdictNote: "",
            variant: "SyaiKit",
            sources: [
                GallerySource(path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift", symbol: "stepCard"),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift",
                    symbol: "G7ApplyStepsView"
                ),
                GallerySource(
                    path: "AccuChekKit/AccuChekUI/Views/Onboarding/SensorPlacementView.swift",
                    symbol: "SensorPlacementView"
                ),
                GallerySource(
                    path: "EversenseKit/EversenseKitUI/Views/Settings/PlacementGuideView.swift",
                    symbol: "PlacementGuideView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "callout",
            title: "Callout (note and caution)",
            tier: .b,
            whatItIs: "A tinted rounded box with an icon and a bulleted body: Syai CalloutKind (note/caution) in the placement steps, plus the note rows in the G7 apply steps.",
            apiSketch: "DeviceCallout(kind:title:) { bullets }",
            kitSpecific: "Colours (accent for note, orange for caution), icons and the copy stay with the kit or become tokens.",
            portCost: "free - a tinted rounded box, a Label and footnote text only",
            verdict: "adopt",
            proposedName: "Callout",
            verdictNote: "",
            variant: "",
            sources: [
                GallerySource(path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift", symbol: "CalloutKind"),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift",
                    symbol: "G7ApplyStepCard"
                )
            ],
            loopKitSymbols: []
        ),
        GalleryCandidate(
            id: "calibration-flow",
            title: "Calibration flow (advice, entry, large-difference warning)",
            tier: .b,
            whatItIs: "The advice page and the plus or minus 40 mg/dL warning are G7-only ideas every CGM needs: G7CalibrationFlowView, AccuChek CalibrationView, LibreTransmitter CalibrationEditView, Trio CalibrationsRootView.",
            apiSketch: "DeviceCalibrationFlow(advice:entry:largeDifferenceThreshold:formatGlucose:onSend:)",
            kitSpecific: "Thresholds such as G7's 40 mg/dL, the advice copy, and the glucose unit formatting stay local.",
            portCost: "medium - needs a glucose formatting protocol to shed DisplayGlucosePreference",
            verdict: "adopt",
            proposedName: "CalibrationFlow",
            verdictNote: "",
            variant: "",
            sources: [
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Calibration/G7CalibrationFlowView.swift",
                    symbol: "G7CalibrationFlowView"
                ),
                GallerySource(path: "AccuChekKit/AccuChekUI/Views/Settings/CalibrationView.swift", symbol: "CalibrationView"),
                GallerySource(
                    path: "LibreTransmitter/LibreTransmitterUI/Views/Settings/CalibrationEditView.swift",
                    symbol: "CalibrationEditView"
                ),
                GallerySource(
                    path: "Trio/Sources/Modules/Calibrations/View/CalibrationsRootView.swift",
                    symbol: "CalibrationsRootView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insetGroupedListStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "DisplayGlucosePreference", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "action-cards",
            title: "Action card grid",
            tier: .b,
            whatItIs: "Two-column icon + title buttons with disabled and warning states: Dana pumpManagementActionCard (stop temp basal, suspend), Medtrum and Omnipod settings.",
            apiSketch: "DeviceActionCard(title:systemImage:iconColor:isDisabled:isWorking:action:)",
            kitSpecific: "Which actions exist, their icons, and the warning colour per state stay local.",
            portCost: "low - GuidanceColors and insulinTintColor become tokens",
            verdict: "adopt-with-changes",
            proposedName: "ActionCards",
            verdictNote: "the pump management card only, and it must also show the temp-basal-stopped state where Set manual temp basal is enabled",
            variant: "",
            sources: [
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift",
                    symbol: "pumpManagementActionCard"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "OmniSettingsView"
                ),
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift",
                    symbol: "MedtrumKitSettings"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insulinTintColor", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "choice-list",
            title: "Choice list (radio row with subtitle, badge, disabled)",
            tier: .a,
            whatItIs: "The same radio control implemented three times: Omnipod PodTypeChooser and PodTypeSelection, Syai SyaiTelemetryTierRow (the only one with a Recommended badge), Dana pump-speed selection.",
            apiSketch: "DeviceChoiceList(options:selection:badge:isDisabled:)",
            kitSpecific: "Option titles and descriptions, and whether a Recommended badge exists, stay local.",
            portCost: "low - CheckmarkListItem is the one real LoopKitUI dependency",
            verdict: "adopt-with-changes",
            proposedName: "ChoiceList",
            verdictNote: "Omnipod PodTypeChooser layout with the indicator on the right to match the insulin type chooser, plus Syai's Recommended badge",
            variant: "",
            sources: [
                GallerySource(path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/PodTypeSelection.swift", symbol: "PodTypeChooser"),
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiTelemetryTierRow.swift",
                    symbol: "SyaiTelemetryTierRow"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsPumpSpeed.swift",
                    symbol: "CheckmarkListItem"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "CheckmarkListItem", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insetGroupedListStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "temp-basal",
            title: "Manual temp basal entry",
            tier: .a,
            whatItIs: "Three files, one form: Dana ManualTempBasalEntryView, Omnipod ManualTempBasalEntryView, Medtrum ManualTempBasalView.",
            apiSketch: "DeviceTempBasalEntry(rate:durations:currentBasal:formatRate:formatDuration:onEnact:)",
            kitSpecific: "The allowed rate and duration ladders (Dana 0 to 200 in steps of 10), the enact closure, and the error copy stay local.",
            portCost: "medium - PumpManagerError and QuantityFormatter with LoopQuantity are LoopKit models",
            verdict: "adopt",
            proposedName: "TempBasalEntry",
            verdictNote: "",
            variant: "",
            sources: [
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/ManualTempBasalEntryView.swift",
                    symbol: "ManualTempBasalEntryView"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/ManualTempBasalEntryView.swift",
                    symbol: "ManualTempBasalEntryView"
                ),
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/ManualTempBasalView.swift",
                    symbol: "ManualTempBasalView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "PumpManagerError", module: "LoopKit"),
                GalleryLoopKitSymbol(name: "QuantityFormatter", module: "LoopKit"),
                GalleryLoopKitSymbol(name: "LoopQuantity", module: "LoopKit")
            ]
        ),
        GalleryCandidate(
            id: "insulin-type",
            title: "Insulin type confirmation",
            tier: .a,
            whatItIs: "Three copies of the same screen: Omnipod, Dana and Minimed InsulinTypeConfirmation.",
            apiSketch: "DeviceInsulinTypeConfirmation(initial:supported:onConfirm:)",
            kitSpecific: "The supported list per pump and the default stay local.",
            portCost: "medium - InsulinType is a LoopKit model; port it or take an id plus display pair",
            verdict: "adopt",
            proposedName: "InsulinTypeConfirmation",
            verdictNote: "",
            variant: "",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/InsulinTypeConfirmation.swift",
                    symbol: "InsulinTypeConfirmation"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Onboarding/InsulinTypeConfirmation.swift",
                    symbol: "InsulinTypeConfirmation"
                ),
                GallerySource(
                    path: "MinimedKit/MinimedKitUI/Views/InsulinTypeConfirmation.swift",
                    symbol: "InsulinTypeConfirmation"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "InsulinType", module: "LoopKit"),
                GalleryLoopKitSymbol(name: "InsulinTypeChooser", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insetGroupedListStyle", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "reservoir",
            title: "Reservoir gauge",
            tier: .a,
            whatItIs: "The same fill/progress idea with different art: Omnipod OmniReservoirView (UIKit gauge), Dana ReservoirView and DanaKitReservoirView.",
            apiSketch: "DeviceReservoirGauge(level:maximum:unit:lowThreshold:)",
            kitSpecific: "Art (the Omnipod UIKit gauge versus the Dana SwiftUI capsule) and the low-reservoir thresholds stay local.",
            portCost: "free - only the LocalizedString helper; the gauge itself is art",
            verdict: "adopt-with-changes",
            proposedName: "ReservoirGauge",
            verdictNote: "a generic capsule, not the pod icon, because only Omnipod has that art",
            variant: "",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniReservoirView.swift",
                    symbol: "OmniReservoirView"
                ),
                GallerySource(path: "DanaKit/DanaKitUI/Views/ReservoirView.swift", symbol: "ReservoirView"),
                GallerySource(path: "DanaKit/DanaKitUI/Views/DanaKitReservoirView.swift", symbol: "DanaKitReservoirView")
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "LocalizedString", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "setup-complete",
            title: "Setup complete",
            tier: .a,
            whatItIs: "Hero image, title, body and a primary button: DanaKitSetupCompleteView, Omnipod SetupCompleteView, G7PairingSuccessView.",
            apiSketch: "DeviceSetupComplete(hero:title:body:footerCard:primaryTitle:onFinish:)",
            kitSpecific: "Hero art, copy, and the scheduled-reminder card Omnipod shows stay local.",
            portCost: "low - appName plus the action button style",
            verdict: "adopt",
            proposedName: "SetupComplete",
            verdictNote: "",
            variant: "G7SensorKit",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/SetupCompleteView.swift",
                    symbol: "SetupCompleteView"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Onboarding/DanaKitSetupCompleteView.swift",
                    symbol: "DanaKitSetupCompleteView"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7PairingSuccessView.swift",
                    symbol: "G7PairingSuccessView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "actionButtonStyle", module: "LoopKitUI")
            ]
        ),
        GalleryCandidate(
            id: "card",
            title: "Card container",
            tier: .a,
            whatItIs: "Three definitions of a 16pt rounded grouped card: Omnipod RoundedCard, the Syai private cardBackground modifier, and inline card backgrounds in Dana settings.",
            apiSketch: "DeviceCard(title:footer:content:) and a deviceCardBackground() modifier",
            kitSpecific: "Corner radius and insets differ (16pt Syai, 8pt and inset 16 Omnipod); those become tokens, not behaviour.",
            portCost: "free - plain SwiftUI shapes",
            verdict: "drop",
            proposedName: "",
            verdictNote: "a section with three rows, not its own component",
            variant: "",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/DesignElements/RoundedCard.swift",
                    symbol: "RoundedCard"
                ),
                GallerySource(path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift", symbol: "cardBackground"),
                GallerySource(path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift", symbol: "RoundedRectangle")
            ],
            loopKitSymbols: []
        ),
        GalleryCandidate(
            id: "composite-device-status-section",
            title: "Sensor status section (hero, lifecycle, status, notices, end action)",
            tier: .b,
            whatItIs: "One settings section that places a device hero image, the lifecycle countdown, the status row, conditional notices and a destructive end action; Syai statusSection is the shape, with G7 sensorCard plus sensorSection, Omnipod pod status with reservoir and Medtrum patchLifecycle as the equivalents.",
            apiSketch: "DeviceStatusSection(status: DeviceStatus, deviceImage: Image, deviceFallback: Image, lifecycle: (@ViewBuilder () -> some View)? = nil, notices: [DeviceNotice] = [], endAction: (() -> Void)? = nil) // required: the status row + both images; slots: lifecycle line, notices, end action",
            kitSpecific: "Colour thresholds, warmup and expiry copy, remaining-time formatting, image height, and which notices a kit can raise.",
            portCost: "medium - the pieces exist; the section needs GuidanceColors and each kit status model behind a protocol",
            verdict: "adopt",
            proposedName: "DeviceStatusSection",
            verdictNote: "",
            variant: "Syai statusSection",
            sources: [
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift",
                    symbol: "statusSection"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift",
                    symbol: "sensorCard"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift",
                    symbol: "sensorSection"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "reservoirStatus"
                ),
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift",
                    symbol: "patchLifecycle"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "status",
            pieces: "device hero image|lifecycle line|status row|notice rows|destructive end action",
        ),
        GalleryCandidate(
            id: "composite-pump-manage-section",
            title: "Pump management section (DanaKit: summary, card grid, sync, configuration)",
            tier: .b,
            whatItIs: "The pump settings screen's manage composition in DanaKit's shape: the pump image and delivery/reservoir summary, the two-column action card grid with the temp basal affordance, the sync row and the configuration rows, in that order.",
            apiSketch: "PumpManageSection(summary: PumpSummary, deviceImage: Image, deviceFallback: Image, lifecycle: (@ViewBuilder () -> some View)? = nil, actions: (@ViewBuilder () -> some View)? = nil, sync: (@ViewBuilder () -> some View)? = nil, configuration: (@ViewBuilder () -> some View)? = nil) // required: summary + both images; slots: lifecycle, actions (kit grid or rows), sync, configuration",
            kitSpecific: "The action layout (Dana grid, Omnipod and Medtrum rows), the pump artwork, which sync and configuration rows exist, and the temp basal limits.",
            portCost: "medium - the pieces exist; the section needs GuidanceColors, insulinTintColor and each kit reservoir and delivery model behind a protocol",
            verdict: "adopt",
            proposedName: "PumpManageSection",
            verdictNote: "I like DanaKit (and Medtrum) best, plus the rule it implies, that a kit must be able to add or remove a setting without adjusting the component.",
            variant: "DanaKit",
            sources: [
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift",
                    symbol: "pumpManagementActionCard"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift",
                    symbol: "reservoirStatus"
                ),
                GallerySource(
                    path: "DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift",
                    symbol: "deliveryStatus"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insulinTintColor", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "manage",
            pieces: "pump image and delivery/reservoir summary|action card grid with the temp basal affordance|sync rows|configuration rows",
        ),
        GalleryCandidate(
            id: "composite-omnipod-manage-section",
            title: "Pump management section (OmnipodKit: summary, action rows, configuration)",
            tier: .b,
            whatItIs: "The same manage composition as composite-pump-manage-section, in OmnipodKit's shape: the Pod image with the delivery and reservoir summary, then an Actions section of plain rows, then Configuration rows. No card grid.",
            apiSketch: "PumpManageSection(summary: PumpSummary, deviceImage: Image, deviceFallback: Image, lifecycle: (@ViewBuilder () -> some View)? = nil, actions: (@ViewBuilder () -> some View)? = nil, sync: (@ViewBuilder () -> some View)? = nil, configuration: (@ViewBuilder () -> some View)? = nil) // required: summary + both images; slots: lifecycle, actions (kit grid or rows), sync, configuration",
            kitSpecific: "The Pod artwork and reservoir mask, the row-shaped actions, the pod lifecycle actions and the configuration rows.",
            portCost: "medium - the pieces exist; the section needs GuidanceColors and the pod delivery and reservoir models behind a protocol",
            verdict: "merge",
            proposedName: "PumpManageSection",
            verdictNote: "Omnipod's arrangement becomes a variant of the same component, not a component of its own.",
            variant: "OmnipodKit",
            sources: [
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "reservoir"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "suspendResumeRow"
                ),
                GallerySource(
                    path: "OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift",
                    symbol: "manualTempBasalRow"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "manage",
            pieces: "Pod image and delivery/reservoir summary|action rows with the temp basal affordance|configuration rows",
        ),
        GalleryCandidate(
            id: "composite-medtrum-manage-section",
            title: "Pump management section (MedtrumKit: patch lifecycle, action rows, configuration)",
            tier: .b,
            whatItIs: "The same manage composition as composite-pump-manage-section, in MedtrumKit's shape: the pump image with the patch lifecycle, the delivery and reservoir pair, then the actions and the sync and status rows in one section, then Configuration.",
            apiSketch: "PumpManageSection(summary: PumpSummary, deviceImage: Image, deviceFallback: Image, lifecycle: (@ViewBuilder () -> some View)? = nil, actions: (@ViewBuilder () -> some View)? = nil, sync: (@ViewBuilder () -> some View)? = nil, configuration: (@ViewBuilder () -> some View)? = nil) // required: summary + both images; slots: lifecycle, actions (kit grid or rows), sync, configuration",
            kitSpecific: "The patch artwork and reservoir gauge, the patch lifecycle line above the summary, and which sync and status rows the kit has.",
            portCost: "medium - the pieces exist; the section needs GuidanceColors, insulinTintColor and the patch lifecycle model behind a protocol",
            verdict: "merge",
            proposedName: "PumpManageSection",
            verdictNote: "Medtrum assembles it the way DanaKit does.",
            variant: "MedtrumKit",
            sources: [
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift",
                    symbol: "patchLifecycle"
                ),
                GallerySource(
                    path: "MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift",
                    symbol: "reservoirStatus"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "insulinTintColor", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "manage",
            pieces: "pump image and patch lifecycle|delivery/reservoir summary|action, sync and status rows|configuration rows",
        ),
        GalleryCandidate(
            id: "composite-onboarding-welcome",
            title: "Onboarding welcome (hero, explanation, guide affordance, continue)",
            tier: .a,
            whatItIs: "The first screen of device setup: a device hero image, a title and explanation, an optional notice, the way into the placement guide and a primary continue. Syai and AccuChek stack a list section and two buttons, G7 leads with a primary pair action and a secondary vendor-app block, LibreLoop is an apply entry with a help button and a next action.",
            apiSketch: "OnboardingWelcome(title: Text, deviceImage: Image, deviceFallback: Image, content: (@ViewBuilder () -> some View)? = nil, actions: (@ViewBuilder () -> some View)? = nil) // required: title + both images; slots: explanation, notice, vendor-app block, guide affordance, continue, cancel",
            kitSpecific: "The artwork and copy, whether the placement-guide affordance exists, and whether the screen offers a second way in such as the vendor app.",
            portCost: "low - the pieces are buttons and text; the kit keeps the copy and the artwork",
            verdict: "adopt",
            proposedName: "OnboardingWelcome",
            verdictNote: "",
            variant: "Syai SyaiOnboardingView",
            sources: [
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiOnboardingView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "AccuChekKit/AccuChekUI/Views/Onboarding/OnboardingView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7StartupView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "LibreLoop/LibreLoopUI/Views/LibreLoopApplySensorView.swift",
                    symbol: "body"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "onboarding",
            pieces: "device hero image|title and explanation|notice|placement-guide affordance|primary continue",
            comparisonTier: "artwork",
            comparisonTierReason: "renders LibreLoop's compiled ApplySensorStep illustrations, whose actool output varies per compile (66 px, delta 31 measured across two derived-data paths)",
            gate: "evidence-only",
        ),
        GalleryCandidate(
            id: "composite-placement-guide",
            title: "Placement and apply guide (figure, step card, note, pager)",
            tier: .a,
            whatItIs: "The illustrated placement and apply guide: per page a step figure, a section label, a title, a body and an optional note, wrapped in page dots and a done or next affordance. G7 and LibreLoop page with a TabView, Syai pages with custom dots and back/next, AccuChek puts the same cards in one scrolling list.",
            apiSketch: "DevicePlacementGuide(deviceImage: Image, deviceFallback: Image, pages: [DeviceGuidePage], footer: (@ViewBuilder () -> some View)? = nil) with DeviceGuidePage(section:title:body:note:image:Image,fallback:Image) // required: the page list and both images; slots: page count and copy, each page note, footer (dots, back/next, done)",
            kitSpecific: "Every illustration and the step copy, whether notes are boxed callouts or plain footnotes, and pager versus list.",
            portCost: "low - own primary button replaces ActionButtonStyle; the step data stays with the kit",
            verdict: "adopt",
            proposedName: "PlacementGuide",
            verdictNote: "",
            variant: "G7 G7ApplyStepCard",
            sources: [
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift",
                    symbol: "G7ApplyStepCard"
                ),
                GallerySource(
                    path: "LibreLoop/LibreLoopUI/Views/LibreLoopApplyHelpPagerView.swift",
                    symbol: "HelpStepCard"
                ),
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift",
                    symbol: "stepCard"
                ),
                GallerySource(
                    path: "AccuChekKit/AccuChekUI/Views/Onboarding/SensorPlacementView.swift",
                    symbol: "SensorPlacementView"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "onboarding",
            pieces: "step figure|section label|step title|body|note callout|page indicator and done",
            comparisonTier: "artwork",
            comparisonTierReason: "renders LibreLoop's compiled HelpStepCard illustration and G7's step figure, whose actool output varies per compile (66 px, delta 31 measured across two derived-data paths)",
            gate: "evidence-only",
        ),
        GalleryCandidate(
            id: "composite-login",
            title: "Login screen (form, account options, error region, submit)",
            tier: .b,
            whatItIs: "The login screen around the reviewed account-login form: a header mark, the credential fields, the account options and their consequence, the inline failure region, the submit with a busy spinner and the skip or cancel. Syai scrolls cards above a pinned button; G7 uses a grouped list with a region picker and puts the error in the form section's footer.",
            apiSketch: "DeviceLoginScreen(title: Text, providerImage: Image, providerFallback: Image, form: (@ViewBuilder () -> some View)? = nil, error: (@ViewBuilder () -> some View)? = nil, actions: (@ViewBuilder () -> some View)? = nil, footer: (@ViewBuilder () -> some View)? = nil) // required: title + both images; slots: form fields, account options, error region, submit, skip/cancel, legal footnote",
            kitSpecific: "The provider mark, the copy about what happens to the password, whether a region picker exists, and whether the login is skippable.",
            portCost: "low - own primary button and spinner replace ActionButtonStyle and ActivityIndicator",
            verdict: "adopt",
            proposedName: "LoginScreen",
            verdictNote: "",
            variant: "Syai SyaiLoginView",
            sources: [
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/Share/G7ShareSignInView.swift",
                    symbol: "body"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "ActionButtonStyle", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "ActivityIndicator", module: "LoopKitUI"),
                GalleryLoopKitSymbol(name: "appName", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "account",
            pieces: "header mark|credential form|account options|inline error region|submit with spinner|skip or cancel",
        ),
        GalleryCandidate(
            id: "composite-account-section",
            title: "Account section (identity, session, lockout, sharing, sign out)",
            tier: .a,
            whatItIs: "The post-login account surface: identity and session rows, a lockout notice with its re-auth action, the data-sharing or upload rows and their footer, and a destructive sign out. Syai renders it as a whole screen, G7 as one section of its settings list, and Syai also as a collapsed entry row.",
            apiSketch: "DeviceAccountSection(account: DeviceAccount, providerImage: Image, providerFallback: Image, rows: (@ViewBuilder () -> some View)? = nil, notice: (@ViewBuilder () -> some View)? = nil, sharing: (@ViewBuilder () -> some View)? = nil, signOut: (() -> Void)? = nil, footnote: (@ViewBuilder () -> some View)? = nil) // required: account + both images; slots: extra rows, lockout notice, sharing rows, sign out, footnote",
            kitSpecific: "The provider, the sharing tiers, the upload-status vocabulary and the sign-out consequences copy.",
            portCost: "low - the rows exist; the section needs GuidanceColors and the account and sharing models behind a protocol",
            verdict: "adopt",
            proposedName: "AccountSection",
            verdictNote: "",
            variant: "Syai SyaiAccountView",
            sources: [
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiAccountView.swift",
                    symbol: "body"
                ),
                GallerySource(
                    path: "G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift",
                    symbol: "shareSection"
                ),
                GallerySource(
                    path: "SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView.swift",
                    symbol: "accountSection"
                )
            ],
            loopKitSymbols: [
                GalleryLoopKitSymbol(name: "guidanceColors", module: "LoopKitUI")
            ],
            kind: "composite",
            area: "account",
            pieces: "identity rows|session state|lockout notice|sharing rows|sign out",
        )
    ]

    /// The Phase 1 entries: the only ones the 15-component contract derives
    /// from. tools/verdicts.py applies the same filter to the registry text.
    static var components: [GalleryCandidate] {
        candidates.filter { $0.kind == "component" }
    }

    /// The Phase 2a composition candidates, registered beside the components
    /// and reviewed as a separate batch.
    static var composites: [GalleryCandidate] {
        candidates.filter { $0.kind == "composite" }
    }

    static func candidate(_ id: String) -> GalleryCandidate? {
        candidates.first { $0.id == id }
    }

    /// Every cited path, deduplicated and in registry order.
    static var citedPaths: [String] {
        var seen = Set<String>()
        var paths: [String] = []
        for candidate in candidates {
            for source in candidate.sources where !seen.contains(source.path) {
                seen.insert(source.path)
                paths.append(source.path)
            }
        }
        return paths
    }
}
