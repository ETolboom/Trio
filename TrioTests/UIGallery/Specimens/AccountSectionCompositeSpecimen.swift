import LoopKitUI
import SwiftUI
import SyaiKit

@testable import G7SensorKitUI
@testable import SyaiKitUI

/// GALLERY: composite-account-section
///
/// Source: `SyaiKit/SyaiKitUI/Views/Settings/SyaiAccountView.swift`
/// (SyaiAccountView: identity and session rows, the lockout notice and its
/// re-auth action, the data-sharing rows and footer, the Log Out action),
/// `G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift` (shareSection: account
/// and last-upload rows, the upload-problem warning, Sign Out, and the
/// signed-out Sign In row with its footnote), and
/// `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView.swift` (accountSection: the
/// collapsed entry row that opens the account screen).
///
/// Tier: A for the Syai screen - `SyaiAccountView` is internal but
/// constructible, so the kit's own screen renders, including its real
/// `SyaiTelemetryTierRow` sharing rows. Tier B for G7 and for Syai's collapsed
/// entry row: `shareSection` and `accountSection` are private members of their
/// settings views, so they are recomposed in a list with fixed values. The
/// expiry date is fixed; the test scheme pins the timezone.
///
/// A composite, not a component: the same account state is a whole screen in
/// Syai, one section of a settings list in G7, and a collapsed row in Syai's
/// settings. Each decides independently which of identity, session, lockout,
/// sharing and sign-out are visible, and in what order.
struct AccountSectionCompositeSpecimen: View {
    @Environment(\.guidanceColors) private var guidanceColors

    /// A fixed date; the scheme pins TZ=Europe/Berlin, so the medium date style
    /// renders the same string on every run.
    private static let refreshExpiry = Date(timeIntervalSince1970: 1_780_000_000)

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Syai SyaiAccountView - Tier A (identity, session, lockout, sharing, log out)") {
                SyaiAccountView(
                    email: "erik@syai.app",
                    sessionValid: true,
                    refreshExpiry: Self.refreshExpiry,
                    accountLockedOutElsewhere: true,
                    telemetryTier: .standard,
                    onSetTelemetryTier: { _ in },
                    onLogOut: {},
                    onLoginAgain: {}
                )
                .frame(height: 820)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("G7 Dexcom Share section - Tier B (signed in with an upload problem, then signed out)") {
                List {
                    Section {
                        LabeledValueView(
                            label: "Account",
                            value: "erik@syai.app"
                        )
                        LabeledValueView(
                            label: "Last Upload",
                            value: "10:24"
                        )
                        warning(
                            title: "Upload Problem",
                            message: "Dexcom Share rejected the last upload. (10:24)"
                        )
                        Button(action: {}) {
                            Text(verbatim: "Sign Out")
                                .foregroundColor(guidanceColors.critical)
                        }
                    } header: {
                        Text(verbatim: "Dexcom Share")
                    }

                    Section {
                        Button(action: {}) {
                            Text(verbatim: "Sign In to Dexcom Share")
                        }
                        Text(
                            verbatim: "Send readings to Dexcom Share so followers keep seeing your glucose in the Dexcom Follow app."
                        )
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    } header: {
                        Text(verbatim: "Dexcom Share")
                    }
                }
                .listStyle(.insetGrouped)
                .frame(height: 520)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("Syai settings account row - Tier B (the collapsed entry shape, signed in with a lockout, then signed out)") {
                List {
                    Section {
                        accountEntryRow
                        Button(action: {}) {
                            Text(verbatim: "Login")
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    /// `shareSection`'s critical warning: a triangle, a headline and a
    /// secondary message.
    private func warning(title: String, message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(guidanceColors.critical)
                .font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: title)
                    .font(.headline)
                Text(verbatim: message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
    }

    /// `accountSection`'s signed-in row: the account label, a warning glyph
    /// when the account is locked out elsewhere, the email and a chevron.
    private var accountEntryRow: some View {
        Button(action: {}) {
            HStack {
                Text(verbatim: "Account")
                    .foregroundColor(.accentColor)
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(guidanceColors.warning)
                    .font(.footnote)
                Spacer()
                Text(verbatim: "erik@syai.app")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(.secondary)
            }
        }
    }

    private func section(
        _ caption: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
