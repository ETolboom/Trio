import SwiftUI

/// One selectable amount in a quick-pick card.
struct QuickPickPill: View {
    let amount: String
    let unit: String
    let unitSpoken: String
    let isSelected: Bool
    let accentColor: Color
    var selectedTextColor: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(amount)
                    .font(.title2.bold())
                Text(unit)
                    .font(.title2)
                    .foregroundStyle(isSelected ? selectedTextColor.opacity(0.85) : .secondary)
            }
            .lineLimit(1)
            // a dose must never be cut to "…", so it may shrink a lot before that happens
            .minimumScaleFactor(0.3)
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(isSelected ? accentColor : Color(.secondarySystemFill))
            .foregroundStyle(isSelected ? selectedTextColor : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(accentColor, lineWidth: 2.5)
                }
            }
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(amount) \(unitSpoken)"))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
