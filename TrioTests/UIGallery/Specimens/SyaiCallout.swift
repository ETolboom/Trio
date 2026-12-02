import SwiftUI

/// GALLERY: callout (shared piece)
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift`
/// (`CalloutKind`, `callout`, `bullet`).
///
/// Tier: B - `CalloutKind`, `callout` and `bullet` are private members of
/// `SyaiSensorPlacementView`, so the box is recomposed here: a `Label` header in
/// the kind's colour, a footnote body at 12% of that colour, 12pt continuous
/// corners. Used by both the `callout` and `guide-carousel` specimens.
struct SyaiCallout<Content: View>: View {
    enum Kind {
        case note
        case caution

        var systemImage: String {
            switch self {
            case .note: return "info.circle.fill"
            case .caution: return "exclamationmark.triangle.fill"
            }
        }

        var color: Color {
            switch self {
            case .note: return .accentColor
            case .caution: return .orange
            }
        }
    }

    let kind: Kind
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label {
                Text(verbatim: title).font(.subheadline.weight(.semibold))
            } icon: {
                Image(systemName: kind.systemImage)
            }
            .foregroundColor(kind.color)

            VStack(alignment: .leading, spacing: 6) {
                content()
            }
            .font(.footnote)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(kind.color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// The bullet row Syai's callouts use.
struct SyaiBullet: View {
    let text: String
    var indented = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(verbatim: "•")
            // The Spacer takes the remaining width, so the text has to be told
            // to wrap at the width it is given instead of truncating.
            Text(verbatim: text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.leading, indented ? 14 : 0)
    }
}
