//
//  SignoffReports.swift
//  FlueFit
//
//  Screens 16 Safety Check & Signoff, 17 Reminders Center, 18 Reports & Export,
//  plus the Reports tab hub.
//

import SwiftUI

// MARK: - 16 Safety Check & Signoff

struct SafetyCheckSignoffView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var strokes: [[CGPoint]] = []
    @State private var saved = false
    @State private var approved = false

    var body: some View {
        let safety = SafetyEngine.readiness(project)
        return Screen {
            SectionHeader(title: "Safety Check & Signoff", subtitle: "Run the safety check and sign off.")

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        ZStack {
                            Circle().stroke(FF.bgSoft, lineWidth: 10).frame(width: 76, height: 76)
                            Circle().trim(from: 0, to: CGFloat(safety.readiness) / 100)
                                .stroke(safety.verdict.color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                .frame(width: 76, height: 76).rotationEffect(.degrees(-90))
                            Text("\(safety.readiness)%").font(.ffHeading(16)).foregroundColor(FF.onCard)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Install Readiness").font(.ffHeading(15)).foregroundColor(FF.onCard)
                            Text(safety.message).font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
                        }
                    }
                    Divider().background(FF.divider)
                    ForEach(0..<safety.checks.count, id: \.self) { i in
                        HStack {
                            Image(systemName: safety.checks[i].1 ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(safety.checks[i].1 ? FF.ok : FF.danger)
                            Text(safety.checks[i].0).font(.ffBody(13)).foregroundColor(FF.onCard)
                            Spacer()
                        }
                    }
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        CardLabel(text: "Signature")
                        Spacer()
                        Button("Clear") { strokes = [] }
                            .font(.ffCaption(11)).foregroundColor(FF.primary)
                    }
                    SignaturePad(lines: $strokes)
                        .frame(height: 150)
                    if let sig = project.signature, let img = UIImage(data: sig), strokes.isEmpty {
                        HStack { Text("Saved signature:").font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
                            Image(uiImage: img).resizable().scaledToFit().frame(height: 40) }
                    }
                }
            }

            if approved {
                VerdictBanner(verdict: .ok, message: "Install approved and signed off on \(Fmt.date(project.approvedDate ?? Date())).")
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Run Safety", icon: "checkmark.shield") {
                    flashToast($saved)
                }
                PrimaryButton(title: "Approve Install", icon: "signature") {
                    let img = strokes.renderImage(size: CGSize(width: 600, height: 200))
                    project.signature = img?.jpegData(compressionQuality: 0.7)
                    project.status = .approved
                    project.approvedDate = Date()
                    approved = true
                    appState.save()
                    flashToast($saved)
                }
            }

            NavCTA("Open Reports", icon: "doc.text") { ReportsExportView(project: $project) }
        }
        .navigationBarTitle("Safety Signoff", displayMode: .inline)
        .saveToast($saved, text: "Signoff saved")
    }
}

// MARK: - 17 Reminders Center

struct RemindersCenterView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var theme: ThemeManager
    @State private var type: ReminderType = .sweep
    @State private var stoveTitle = ""
    @State private var when = Date().addingTimeInterval(60 * 60 * 24 * 30)
    @State private var repeatInterval: RepeatInterval = .yearly
    @State private var saved = false
    @State private var permissionDenied = false

    var body: some View {
        Screen {
            SectionHeader(title: "Reminders Center", subtitle: "Local nudges for safe operation.")

            if !theme.notificationsEnabled {
                VerdictBanner(verdict: .attention, message: "Notifications are off in Settings — reminders won't alert.")
            }

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Reminder Type")
                    ChipRow(items: ReminderType.allCases, label: { $0.rawValue }, selection: $type)
                    LabeledField(label: "Stove (optional)", placeholder: "Which install?", text: $stoveTitle)
                    CardLabel(text: "When")
                    DatePicker("", selection: $when, displayedComponents: [.date, .hourAndMinute])
                        .labelsHidden().accentColor(FF.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    CardLabel(text: "Repeat")
                    ChipRow(items: RepeatInterval.allCases, label: { $0.rawValue }, selection: $repeatInterval)
                }
            }

            PrimaryButton(title: "Add Reminder", icon: "bell.badge") {
                NotificationManager.shared.requestAuthorization { granted in
                    if granted {
                        var r = ReminderItem()
                        r.type = type
                        r.stoveTitle = stoveTitle
                        r.fireDate = when
                        r.repeatInterval = repeatInterval
                        appState.addReminder(r)
                        flashToast($saved)
                    } else {
                        permissionDenied = true
                    }
                }
            }

            if permissionDenied {
                Text("Enable notifications in iOS Settings to receive reminders.")
                    .font(.ffCaption(11)).foregroundColor(FF.danger)
            }

            if !appState.reminders.isEmpty {
                SectionHeader(title: "Scheduled", subtitle: "\(appState.reminders.count) active")
                ForEach(appState.reminders) { r in
                    Card {
                        HStack(spacing: 12) {
                            Image(systemName: r.type.icon).foregroundColor(FF.primary).font(.system(size: 20)).frame(width: 28)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.type.rawValue).font(.ffHeading(14)).foregroundColor(FF.onCard)
                                Text("\(Fmt.dateTime(r.fireDate)) · \(r.repeatInterval.rawValue)")
                                    .font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
                            }
                            Spacer()
                            Button(action: { appState.deleteReminder(r) }) {
                                Image(systemName: "trash").foregroundColor(FF.danger).font(.system(size: 14))
                            }
                        }
                    }
                }
            }
        }
        .navigationBarTitle("Reminders", displayMode: .inline)
        .saveToast($saved, text: "Reminder scheduled")
    }
}

// MARK: - 18 Reports & Export

struct ReportsExportView: View {
    @Binding var project: StoveProject
    @State private var includeFlue = true
    @State private var includeClearances = true
    @State private var includeHearth = true
    @State private var includeSafety = true
    @State private var includeCost = true
    @State private var shareURL: URL? = nil
    @State private var showShare = false
    @State private var saved = false

    var body: some View {
        Screen {
            SectionHeader(title: "Reports & Export", subtitle: "Build a clean local report or PDF.")

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Include Sections")
                    ToggleRow(title: "Flue & Draught", isOn: $includeFlue)
                    ToggleRow(title: "Clearances", isOn: $includeClearances)
                    ToggleRow(title: "Hearth", isOn: $includeHearth)
                    ToggleRow(title: "Safety", isOn: $includeSafety)
                    ToggleRow(title: "Cost", isOn: $includeCost)
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 8) {
                    CardLabel(text: "Preview")
                    ForEach(0..<sections().count, id: \.self) { i in
                        Text(sections()[i].0).font(.ffHeading(13)).foregroundColor(FF.primaryActive)
                        ForEach(sections()[i].1, id: \.self) { line in
                            Text("• \(line)").font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
                        }
                    }
                }
            }

            PrimaryButton(title: "Export PDF", icon: "square.and.arrow.up") {
                if let url = PDFGenerator.makeReport(title: project.title, sections: sections()) {
                    shareURL = url
                    showShare = true
                }
            }
            SecondaryButton(title: "Generate Report", icon: "doc.text") {
                flashToast($saved)
            }
        }
        .navigationBarTitle("Reports", displayMode: .inline)
        .saveToast($saved, text: "Report generated")
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
    }

    private func sections() -> [(String, [String])] {
        var s: [(String, [String])] = []
        let p = project
        s.append(("Appliance", [
            "Title: \(p.title)",
            "Appliance: \(p.appliance.rawValue) · \(p.fuel.rawValue)",
            "Output: \(Fmt.kw(p.outputKW)) · Outlet Ø\(Int(p.outletDiameter))mm"
        ]))
        if includeFlue {
            let fl = FlueSizingEngine.evaluate(p)
            let d = DraughtEngine.evaluate(p)
            s.append(("Flue & Draught", [
                "Chosen Ø\(Int(p.chosenDiameter))mm (min \(Int(fl.minDiameter))mm) — \(fl.verdict.rawValue)",
                "Height \(String(format: "%.1f", p.totalHeight))m, above ridge \(String(format: "%.1f", p.aboveRidge))m",
                "Draught \(d.score)/100 — \(d.band)"
            ]))
        }
        if includeClearances {
            let c = ClearanceEngine.evaluate(p)
            s.append(("Clearances", [
                "Wall \(Int(p.wallClearance))mm (need \(Int(c.requiredWall))mm) — \(c.wallVerdict.rawValue)",
                "Beam \(Int(p.beamClearance))mm (need \(Int(c.requiredBeam))mm) — \(c.beamVerdict.rawValue)",
                "Heat shield: \(p.heatShield ? "Yes" : "No")"
            ]))
        }
        if includeHearth {
            let h = HearthEngine.evaluate(p)
            s.append(("Hearth", [
                "\(Int(p.hearthWidth))×\(Int(p.hearthDepth))mm, \(Int(p.hearthThickness))mm thick",
                "Front projection \(Int(p.frontProjection))mm — \(h.verdict.rawValue)",
                "Material: \(p.hearthMaterial.rawValue)"
            ]))
        }
        if includeSafety {
            let sf = SafetyEngine.readiness(p)
            s.append(("Safety", [
                "Readiness \(sf.readiness)% — \(sf.verdict.rawValue)",
                "CO alarm: \(p.coAlarm ? "Fitted" : "MISSING — required")",
                "Sweep \(p.sweepPerYear)×/yr"
            ]))
        }
        if includeCost {
            let cost = CostEngine.evaluate(p)
            s.append(("Cost", [
                "Subtotal \(Fmt.money(cost.subtotal, currency: p.currency))",
                "Reserve \(Fmt.money(cost.reserve, currency: p.currency))",
                "Total \(Fmt.money(cost.total, currency: p.currency))"
            ]))
        }
        return s
    }
}

// MARK: - Reports tab hub

struct ReportsHubView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            FF.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: "Reports & Tools", subtitle: "Export, reminders and settings.")

                    HStack(spacing: 12) {
                        NavigationLink(destination: RemindersCenterView()) {
                            hubTile(icon: "bell.badge.fill", title: "Reminders",
                                    subtitle: "\(appState.reminders.count) active", tint: FF.primary)
                        }.buttonStyle(PlainButtonStyle())
                        NavigationLink(destination: SettingsView()) {
                            hubTile(icon: "gearshape.fill", title: "Settings",
                                    subtitle: "Theme · units", tint: FF.chimney)
                        }.buttonStyle(PlainButtonStyle())
                    }

                    SectionHeader(title: "Per-Install Reports", subtitle: "Pick a stove to export")

                    if appState.projects.isEmpty {
                        EmptyHint(icon: "doc.text", title: "No installs yet",
                                  message: "Create a stove on the Stoves tab to generate a report.")
                    } else {
                        ForEach(appState.projects) { project in
                            NavigationLink(destination: ReportsExportView(project: appState.binding(for: project))) {
                                StoveRow(project: project)
                            }.buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 18).padding(.vertical, 16)
            }
        }
        .navigationBarTitle("Reports", displayMode: .inline)
    }

    private func hubTile(icon: String, title: String, subtitle: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).font(.system(size: 24)).foregroundColor(tint)
            Text(title).font(.ffHeading(16)).foregroundColor(FF.onCard)
            Text(subtitle).font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(FF.cardWhite)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(FF.cardBorder, lineWidth: 1))
        .cornerRadius(18)
    }
}
