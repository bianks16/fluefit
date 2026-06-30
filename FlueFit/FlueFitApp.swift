//
//  FlueFitApp.swift
//  FlueFit
//
//  App entry point. Injects app-wide state, applies the chosen theme,
//  and hosts the root flow coordinator.
//

import SwiftUI

@main
struct FlueFitApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var theme = ThemeManager()

    init() {
        // Style the UIKit-backed bars to match the dark navy theme.
        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.backgroundColor = UIColor(FF.bg)
        nav.titleTextAttributes = [.foregroundColor: UIColor.white]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = UIColor(FF.primary)
        UITableView.appearance().backgroundColor = .clear
        UITextView.appearance().backgroundColor = .clear
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(theme)
                .preferredColorScheme(theme.theme.colorScheme)
        }
    }
}
