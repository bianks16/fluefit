//
//  Components.swift
//  FlueFit
//
//  Reusable styled UI components — buttons, cards, fields, chips, pills.
//

import SwiftUI

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            let gen = UIImpactFeedbackGenerator(style: .medium)
            gen.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.ffHeading(16))
            }
            .foregroundColor(FF.bg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(FF.fireGradient)
            .cornerRadius(15)
            .shadow(color: FF.fireGlow, radius: 14, x: 0, y: 6)
            .scaleEffect(pressed ? 0.96 : 1)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(DragGesture(minimumDistance: 0)
            .onChanged { _ in withAnimation(.ffSpring) { pressed = true } }
            .onEnded { _ in withAnimation(.ffSpring) { pressed = false } })
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        }) {
            HStack(spacing: 7) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.ffHeading(15))
            }
            .foregroundColor(FF.bg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(FF.secondary)
            .cornerRadius(14)
            .shadow(color: FF.yellowGlow, radius: 10, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct GhostButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.ffBody(15))
            }
            .foregroundColor(FF.chimney)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(FF.bgSoft)
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(FF.chimney.opacity(0.4), lineWidth: 1))
            .cornerRadius(13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DangerButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.ffHeading(15))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(FF.danger)
            .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Card

struct Card<Content: View>: View {
    var tint: Color = FF.cardWhite
    let content: Content
    init(tint: Color = FF.cardWhite, @ViewBuilder content: () -> Content) {
        self.tint = tint
        self.content = content()
    }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tint)
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(FF.cardBorder, lineWidth: 1))
            .cornerRadius(18)
            .shadow(color: FF.shadow.opacity(0.4), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Section header (white, on dark bg)

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.ffHeading(18)).foregroundColor(FF.heading)
            if let s = subtitle {
                Text(s).font(.ffCaption(12)).foregroundColor(FF.onCardInactive)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Card field label

struct CardLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.ffCaption(11))
            .foregroundColor(FF.onCardSecondary)
    }
}

// MARK: - Text input field (on a card)

struct FFTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboard)
            .font(.ffBody(16))
            .foregroundColor(FF.onCard)
            .padding(.horizontal, 12).padding(.vertical, 11)
            .background(FF.cardBlue)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(FF.cardBorder, lineWidth: 1))
            .cornerRadius(11)
    }
}

struct LabeledField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CardLabel(text: label)
            FFTextField(placeholder: placeholder, text: $text, keyboard: keyboard)
        }
    }
}

// MARK: - Numeric field bound to Double

struct NumberField: View {
    let label: String
    @Binding var value: Double
    var unit: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CardLabel(text: unit.isEmpty ? label : "\(label) (\(unit))")
            TextField("0", text: Binding(
                get: { value == 0 ? "" : trimmed(value) },
                set: { value = Double($0.replacingOccurrences(of: ",", with: ".")) ?? 0 }
            ))
            .keyboardType(.decimalPad)
            .font(.ffBody(16))
            .foregroundColor(FF.onCard)
            .padding(.horizontal, 12).padding(.vertical, 11)
            .background(FF.cardBlue)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(FF.cardBorder, lineWidth: 1))
            .cornerRadius(11)
        }
    }
    private func trimmed(_ d: Double) -> String {
        d == d.rounded() ? String(Int(d)) : String(d)
    }
}

// MARK: - Chip selector

struct Chip: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.ffSpring) { action() }
        }) {
            Text(title)
                .font(.ffCaption(13))
                .foregroundColor(selected ? FF.bg : FF.onCardSecondary)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(selected ? FF.primary : FF.cardBlue)
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .stroke(selected ? Color.clear : FF.cardBorder, lineWidth: 1))
                .cornerRadius(20)
                .shadow(color: selected ? FF.fireGlow : Color.clear, radius: 8, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ChipRow<T: Hashable>: View {
    let items: [T]
    let label: (T) -> String
    @Binding var selection: T
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    Chip(title: label(item), selected: item == selection) {
                        selection = item
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }
}

// MARK: - Status pill

struct StatusPill: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text.uppercased())
            .font(.ffCaption(10))
            .foregroundColor(.white)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(color)
            .cornerRadius(8)
    }
}

// MARK: - Toggle row (on card)

struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    var body: some View {
        HStack {
            Text(title).font(.ffBody(15)).foregroundColor(FF.onCard)
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: FF.primary))
        }
    }
}

// MARK: - Stat tile (dark)

struct StatTile: View {
    let value: String
    let caption: String
    var color: Color = FF.primary
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.ffNumber(24)).foregroundColor(color)
            Text(caption.uppercased()).font(.ffCaption(9)).foregroundColor(FF.onCardInactive)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(FF.bgSoft)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FF.divider, lineWidth: 1))
    }
}

// MARK: - Result row inside a card

struct ResultRow: View {
    let label: String
    let value: String
    var color: Color = FF.onCard
    var body: some View {
        HStack {
            Text(label).font(.ffBody(14)).foregroundColor(FF.onCardSecondary)
            Spacer()
            Text(value).font(.ffHeading(15)).foregroundColor(color)
        }
    }
}

// MARK: - Toast / confirmation banner

struct SavedBanner: View {
    let text: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
            Text(text).font(.ffBody(14))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(FF.ok)
        .cornerRadius(14)
        .shadow(color: FF.shadow, radius: 12, x: 0, y: 6)
    }
}

// MARK: - Empty state

struct EmptyHint: View {
    let icon: String
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 44, weight: .light))
                .foregroundColor(FF.chimney.opacity(0.7))
            Text(title).font(.ffHeading(17)).foregroundColor(FF.heading)
            Text(message).font(.ffBody(13)).foregroundColor(FF.onCardInactive)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 24)
    }
}
