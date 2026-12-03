import LoopKitUI
import SwiftUI
import UIKit

@testable import G7SensorKitUI
@testable import SyaiKitUI

/// GALLERY: composite-login
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift`
/// (SyaiLoginView: header, credential card, keep-logged-in card, inline error
/// region, bottom Log In) and
/// `G7SensorKit/G7SensorKitUI/Views/Share/G7ShareSignInView.swift`
/// (G7ShareSignInView: explanation section, form with the region picker, error
/// in the section footer, Sign In and Not Now).
///
/// Tier: B for the Syai screen. `SyaiLoginView` takes a `SyaiLoginViewModel`,
/// which needs a live `SyaiCGMManager`, so the screen is recomposed here in the
/// kit's order with fixed values; the pieces it renders are the kit's own
/// `ActionButtonStyle` and `ActivityIndicator`. Tier A for G7: the view is
/// internal but constructible, so the kit's own screen renders with empty
/// closures.
///
/// A composite, not a component: it owns the header mark, the form, the account
/// options and their consequence, the inline failure region, and the
/// skip/cancel affordance. The reviewed `account-login` candidate is the two
/// fields and the button; this is the screen around it, and both stay.
struct AccountLoginCompositeSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section("Syai SyaiLoginView - Tier B (idle: header, form, account options)") {
                SyaiLoginScreen(state: .idle)
                    .frame(height: 540)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("Syai SyaiLoginView - Tier B (inline failure region, busy submit)") {
                SyaiLoginScreen(state: .failed)
                    .frame(height: 620)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            section("G7 G7ShareSignInView - Tier A (explanation, form with region, Sign In and Not Now)") {
                G7ShareSignInView(signIn: { _ in }, didFinish: {}, didSkip: {})
                    .frame(height: 640)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

// MARK: - SyaiLoginView, recomposed

/// `SyaiLoginView`'s contents in the kit's order: header, credential card,
/// keep-logged-in card with its consequence, then the inline failure region,
/// with the submit action pinned to the bottom.
private struct SyaiLoginScreen: View {
    enum State {
        case idle
        case failed
    }

    let state: State

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    credentialsCard
                    keepLoggedInCard
                    if state == .failed {
                        errorCard
                    }
                }
                .padding()
            }

            submitButton
        }
        .background(Color(UIColor.systemGroupedBackground))
    }

    private var header: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.15))
                    .frame(width: 76, height: 76)
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(.accentColor)
            }
            Text(verbatim: "Sign in to Syai")
                .font(.title2).bold()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var credentialsCard: some View {
        VStack(spacing: 0) {
            fieldRow(icon: "envelope.fill") {
                TextField(
                    String(localized: "Email", comment: "email field placeholder"),
                    text: .constant(state == .failed ? "erik@example.com" : "")
                )
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            }
            Divider().padding(.leading, 54)
            fieldRow(icon: "lock.fill") {
                SecureField(
                    String(localized: "Password", comment: "password field placeholder"),
                    text: .constant("")
                )
            }
        }
        .cardBackground()
    }

    private var keepLoggedInCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: .constant(true)) {
                Label {
                    Text(verbatim: "Keep me logged in")
                } icon: {
                    Image(systemName: "key.fill").foregroundColor(.accentColor)
                }
            }
            Text(
                verbatim: "Your session stays signed in for months. Your password is kept in the iOS Keychain so Trio can sign you back in if the session expires."
            )
            .font(.footnote)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .cardBackground()
    }

    /// The inline failure region: a tinted card above the submit action.
    private var errorCard: some View {
        Label {
            Text(verbatim: "Failed to login: The email or password is incorrect.")
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
        }
        .font(.footnote)
        .foregroundColor(.red)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var submitButton: some View {
        Button(action: {}) {
            HStack {
                if state == .failed {
                    ActivityIndicator(isAnimating: .constant(true), style: .medium)
                }
                Text(verbatim: "Log In")
            }
        }
        .buttonStyle(ActionButtonStyle())
        .disabled(state == .failed)
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color(UIColor.systemGroupedBackground))
    }

    private func fieldRow<Content: View>(
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 24)
            content()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

/// `cardBackground()` is a private modifier in `SyaiLoginView.swift`; the same
/// 16pt rounded secondary-grouped card is reproduced here.
private extension View {
    func cardBackground() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
