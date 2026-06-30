//
//  SettingsView.swift
//  FlueFit
//
//  Theme, units, currency, notifications, data — every control fully wired.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var appState: AppState
    @State private var showResetAlert = false
    @State private var saved = false
    @State private var shareURL: URL? = nil
    @State private var showShare = false

    var body: some View {
        Screen {
            SectionHeader(title: "Settings", subtitle: "Appearance, units and your local data.")

            // Appearance
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Theme")
                    HStack(spacing: 8) {
                        ForEach(AppTheme.allCases) { t in
                            Chip(title: t.rawValue, selected: theme.theme == t) {
                                theme.theme = t
                            }
                        }
                    }
                    Text("Applies immediately across the whole app.")
                        .font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                }
            }

            // Units & currency
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Units")
                    HStack(spacing: 8) {
                        ForEach(LengthUnit.allCases) { u in
                            Chip(title: u == .metric ? "Metric" : "Imperial", selected: theme.unit == u) {
                                theme.unit = u
                            }
                        }
                    }
                    Divider().background(FF.divider)
                    CardLabel(text: "Default Currency")
                    HStack(spacing: 8) {
                        ForEach(ThemeManager.currencies, id: \.self) { c in
                            Chip(title: c, selected: theme.currency == c) { theme.currency = c }
                        }
                    }
                }
            }

            // Notifications
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    ToggleRow(title: "Maintenance Reminders", isOn: $theme.notificationsEnabled)
                    Text(theme.notificationsEnabled
                         ? "Sweep, CO-alarm and cowl reminders can be scheduled."
                         : "Scheduling is paused; existing reminders are cancelled.")
                        .font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                }
            }
            .onChange(of: theme.notificationsEnabled) { on in
                if on {
                    NotificationManager.shared.requestAuthorization()
                    for r in appState.reminders { NotificationManager.shared.schedule(r) }
                } else {
                    NotificationManager.shared.cancelAll()
                }
            }

            // Data
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Data")
                    HStack {
                        Text("Stoves stored").font(.ffBody(14)).foregroundColor(FF.onCard)
                        Spacer()
                        Text("\(appState.projects.count)").font(.ffHeading(15)).foregroundColor(FF.primary)
                    }
                    HStack {
                        Text("Reminders").font(.ffBody(14)).foregroundColor(FF.onCard)
                        Spacer()
                        Text("\(appState.reminders.count)").font(.ffHeading(15)).foregroundColor(FF.primary)
                    }
                    SecondaryButton(title: "Export Data (JSON)", icon: "square.and.arrow.up") {
                        exportData()
                    }
                    DangerButton(title: "Reset All Data", icon: "trash") {
                        showResetAlert = true
                    }
                }
            }

            // Disclaimer
            Card(tint: FF.cardBlue) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Safety Disclaimer", systemImage: "exclamationmark.shield.fill")
                        .font(.ffHeading(14)).foregroundColor(FF.danger)
                    Text("Flue Fit gives planning-grade estimates only. Installation and commissioning must be carried out by a licensed / certified professional to local codes. A working CO alarm is mandatory.")
                        .font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text("Flue Fit · all data stored locally · no account")
                .font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .navigationBarTitle("Settings", displayMode: .inline)
        .saveToast($saved, text: "Saved")
        .alert(isPresented: $showResetAlert) {
            Alert(title: Text("Reset all data?"),
                  message: Text("This permanently deletes every stove and reminder."),
                  primaryButton: .destructive(Text("Delete")) {
                      appState.resetAll(); flashToast($saved)
                  },
                  secondaryButton: .cancel())
        }
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
    }

    private func exportData() {
        let enc = JSONEncoder()
        enc.outputFormatting = .prettyPrinted
        guard let data = try? enc.encode(appState.projects) else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FlueFit-data.json")
        try? data.write(to: url)
        shareURL = url
        showShare = true
    }
}
