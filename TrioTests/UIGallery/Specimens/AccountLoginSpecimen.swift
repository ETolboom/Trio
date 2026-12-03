import LoopKitUI
import SwiftUI

/// GALLERY: account-login
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift`
/// (SyaiLoginView).
///
/// Tier: B - the screen needs a live `SyaiLoginViewModel`, so the composition is
/// reproduced with fixed values: the circled account glyph, the card with two
/// icon field rows, the keychain toggle and its footnote, the red error banner,
/// and the pinned primary button. The button style is LoopKitUI's
/// `ActionButtonStyle`, i.e. the same one the screen uses (Tier A sub-view).
///
/// G7's `G7ShareSignInView` is the other take on this screen: a grouped list
/// with the same field rows, a server picker and a skip option.
struct AccountLoginSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            credentialsCard
            keepLoggedIn
            errorBanner
            loginButton
        }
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
            Text("Sign in to Syai", comment: "login header")
                .font(.title2).bold()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var credentialsCard: some View {
        VStack(spacing: 0) {
            fieldRow(icon: "envelope.fill") {
                Text(verbatim: "erik@example.com")
                    .foregroundColor(.secondary)
            }
            Divider().padding(.leading, 54)
            fieldRow(icon: "lock.fill") {
                Text(verbatim: "••••••••••")
                    .foregroundColor(.secondary)
            }
        }
        .cardBackground()
    }

    private var keepLoggedIn: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: .constant(true)) {
                Label {
                    Text("Keep me logged in", comment: "keep logged in toggle")
                } icon: {
                    Image(systemName: "key.fill").foregroundColor(.accentColor)
                }
            }
            Text(
                "Your session stays signed in for months. Your password is kept in the iOS Keychain so Trio can sign you back in if the session expires.",
                comment: "login password footer"
            )
            .font(.footnote)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .cardBackground()
    }

    private var errorBanner: some View {
        Label {
            Text(verbatim: "Failed to login: the server did not accept these credentials.")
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

    private var loginButton: some View {
        Button(action: {}) {
            Text("Log In", comment: "log in button")
        }
        .buttonStyle(ActionButtonStyle())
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

/// Syai's private `cardBackground()`: 16pt continuous corners on the grouped
/// secondary background.
private extension View {
    func cardBackground() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
