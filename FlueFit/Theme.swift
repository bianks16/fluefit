//
//  Theme.swift
//  FlueFit
//
//  Design system: colors, gradients, typography, shadows.
//  Dark-navy construction palette with fire-orange + hearth-yellow accents.
//

import SwiftUI

// MARK: - Color from hex

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r, g, b, a: Double
        switch s.count {
        case 8: // ARGB or RGBA - treat as RGBA
            r = Double((rgb & 0xFF000000) >> 24) / 255
            g = Double((rgb & 0x00FF0000) >> 16) / 255
            b = Double((rgb & 0x0000FF00) >> 8) / 255
            a = Double(rgb & 0x000000FF) / 255
        case 6:
            r = Double((rgb & 0xFF0000) >> 16) / 255
            g = Double((rgb & 0x00FF00) >> 8) / 255
            b = Double(rgb & 0x0000FF) / 255
            a = 1
        default:
            r = 1; g = 1; b = 1; a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

// MARK: - Palette

enum FF {
    // Backgrounds
    static let bg = Color(hex: "0E1A2C")
    static let bgDeep = Color(hex: "091322")
    static let bgSoft = Color(hex: "14253A")

    // Cards
    static let cardWhite = Color(hex: "FFFFFF")
    static let cardBlue = Color(hex: "E7F0FB")
    static let cardHover = Color(hex: "DBE9F7")
    static let cardBorder = Color(hex: "C6D8ED")
    static let divider = Color(red: 120/255, green: 170/255, blue: 255/255, opacity: 0.12)

    // Primary (fire orange)
    static let primary = Color(hex: "F7791A")
    static let primaryActive = Color(hex: "E06509")
    static let primaryGlow = Color(hex: "FF9A4D")

    // Secondary (hearth yellow)
    static let secondary = Color(hex: "F4C32C")
    static let secondaryGlow = Color(hex: "FFD964")

    // Semantic fills
    static let chimney = Color(hex: "4DA3F0")
    static let smoke = Color(hex: "F7791A")
    static let clearanceZone = Color(hex: "FF9A4D")
    static let hearth = Color(hex: "F4C32C")

    // Statuses
    static let ok = Color(hex: "38C172")
    static let working = Color(hex: "4DA3F0")
    static let attention = Color(hex: "F4C32C")
    static let danger = Color(hex: "EF4444")

    // Text
    static let heading = Color(hex: "FFFFFF")
    static let onCard = Color(hex: "102A4A")
    static let onCardSecondary = Color(hex: "44587A")
    static let onCardInactive = Color(hex: "8AA0BE")

    // Effects
    static let fireGlow = Color(red: 247/255, green: 121/255, blue: 26/255, opacity: 0.36)
    static let yellowGlow = Color(red: 244/255, green: 195/255, blue: 44/255, opacity: 0.26)
    static let shadow = Color(red: 0, green: 0, blue: 0, opacity: 0.55)

    // Gradients
    static var bgGradient: LinearGradient {
        LinearGradient(colors: [bgDeep, bg, bgSoft],
                       startPoint: .top, endPoint: .bottom)
    }
    static var fireGradient: LinearGradient {
        LinearGradient(colors: [primaryGlow, primary, primaryActive],
                       startPoint: .top, endPoint: .bottom)
    }
    static var draughtGradient: LinearGradient {
        LinearGradient(colors: [primary.opacity(0.0), primary.opacity(0.85), secondary],
                       startPoint: .bottom, endPoint: .top)
    }
    static var chimneyGradient: LinearGradient {
        LinearGradient(colors: [chimney.opacity(0.6), chimney],
                       startPoint: .leading, endPoint: .trailing)
    }
}

// MARK: - Typography

extension Font {
    static func ffTitle(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
    static func ffHeading(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func ffBody(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func ffCaption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func ffNumber(_ size: CGFloat = 30) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
}

// MARK: - Reusable spring

extension Animation {
    static var ffSpring: Animation { .spring(response: 0.4, dampingFraction: 0.7) }
}
