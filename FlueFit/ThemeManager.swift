//
//  ThemeManager.swift
//  FlueFit
//
//  App-wide preferences: theme appearance, units, currency, notifications.
//  Backed by UserDefaults; publishes changes so the whole app repaints.
//

import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system = "System"
    case dark = "Dark"
    case light = "Light"
    var id: String { rawValue }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

final class ThemeManager: ObservableObject {
    @Published var theme: AppTheme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: "ff.theme") }
    }
    @Published var unit: LengthUnit {
        didSet { UserDefaults.standard.set(unit.rawValue, forKey: "ff.unit") }
    }
    @Published var currency: String {
        didSet { UserDefaults.standard.set(currency, forKey: "ff.currency") }
    }
    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "ff.notif") }
    }

    static let currencies = ["£", "$", "€", "₽", "kr"]

    init() {
        let d = UserDefaults.standard
        theme = AppTheme(rawValue: d.string(forKey: "ff.theme") ?? "") ?? .dark
        unit = LengthUnit(rawValue: d.string(forKey: "ff.unit") ?? "") ?? .metric
        currency = d.string(forKey: "ff.currency") ?? "£"
        notificationsEnabled = d.object(forKey: "ff.notif") as? Bool ?? true
    }
}
