//
//  PlanningScreens.swift
//  FlueFit
//
//  Screens 10 Sweeping & Safety, 11 Material List, 12 Cost Estimate, 13 Layout Board.
//

import SwiftUI

// MARK: - 10 Sweeping & Safety

struct SweepingSafetyView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let rec = SafetyEngine.recommendedSweep(fuel: project.fuel)
        return Screen {
            SectionHeader(title: "Sweeping & Safety", subtitle: "Plan sweeping and a CO alarm.")

            Card {
                HStack(spacing: 12) {
                    StatTile(value: "\(rec)×", caption: "Sweep / yr (rec)", color: FF.chimney)
                    StatTile(value: "\(project.sweepPerYear)×", caption: "Planned", color: FF.primary)
                    StatTile(value: project.coAlarm ? "Yes" : "No", caption: "CO Alarm",
                             color: project.coAlarm ? FF.ok : FF.danger)
                }
            }

            if !project.coAlarm {
                VerdictBanner(verdict: .danger, message: "A CO alarm is mandatory — fit and test before use.")
            }

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Sweep Frequency / year: \(project.sweepPerYear)")
                    Stepper("", value: $project.sweepPerYear, in: 1...4).labelsHidden().accentColor(FF.primary)
                    ToggleRow(title: "CO Alarm Fitted & Tested", isOn: $project.coAlarm)
                    Divider().background(FF.divider)
                    CardLabel(text: "Checks")
                    ForEach($project.safetyChecks) { $item in
                        Button(action: { item.done.toggle() }) {
                            HStack {
                                Image(systemName: item.done ? "checkmark.square.fill" : "square")
                                    .foregroundColor(item.done ? FF.ok : FF.onCardInactive)
                                Text(item.title).font(.ffBody(14)).foregroundColor(FF.onCard)
                                Spacer()
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }

            SecondaryButton(title: "Set Safety", icon: "checkmark") {
                appState.save(); flashToast($saved)
            }
            NavCTA("Open Material List") { MaterialListView(project: $project) }
        }
        .navigationBarTitle("Sweeping & Safety", displayMode: .inline)
        .saveToast($saved, text: "Safety saved")
    }
}

// MARK: - 11 Material List

struct MaterialListView: View {
    @Binding var project: StoveProject
    @State private var saved = false
    @EnvironmentObject var appState: AppState

    var body: some View {
        let items = MaterialEngine.list(project)
        return Screen {
            SectionHeader(title: "Material List", subtitle: "Full stove and flue material list.")

            Card {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(0..<items.count, id: \.self) { i in
                        HStack(spacing: 10) {
                            Image(systemName: "shippingbox.fill").foregroundColor(FF.secondary).font(.system(size: 14))
                            Text(items[i]).font(.ffBody(14)).foregroundColor(FF.onCard)
                            Spacer()
                        }
                        .padding(.vertical, 9)
                        if i < items.count - 1 { Divider().background(FF.divider) }
                    }
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Build List", icon: "list.bullet") {
                    flashToast($saved)
                }
                GhostButton(title: "Share") { shareList(items) }
            }
            NavCTA("Open Cost Estimate") { CostEstimateView(project: $project) }
        }
        .navigationBarTitle("Material List", displayMode: .inline)
        .saveToast($saved, text: "List built")
    }

    private func shareList(_ items: [String]) {
        let text = "Flue Fit — \(project.title)\nMaterials:\n" + items.map { "• \($0)" }.joined(separator: "\n")
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        UIApplication.shared.windows.first?.rootViewController?
            .present(av, animated: true)
    }
}

// MARK: - 12 Cost Estimate

struct CostEstimateView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var theme: ThemeManager
    @State private var newName = ""
    @State private var newAmount: Double = 0
    @State private var saved = false

    var body: some View {
        let r = CostEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Cost Estimate", subtitle: "Add up stove, flue and install.")

            Card {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(project.costItems) { item in
                        HStack {
                            Text(item.name).font(.ffBody(14)).foregroundColor(FF.onCard)
                            Spacer()
                            Text(Fmt.money(item.amount, currency: project.currency))
                                .font(.ffHeading(14)).foregroundColor(FF.onCard)
                            Button(action: { project.costItems.removeAll { $0.id == item.id } }) {
                                Image(systemName: "minus.circle.fill").foregroundColor(FF.danger).font(.system(size: 14))
                            }
                        }
                        Divider().background(FF.divider)
                    }
                    ResultRow(label: "Subtotal", value: Fmt.money(r.subtotal, currency: project.currency))
                    ResultRow(label: "Reserve (10%)", value: Fmt.money(r.reserve, currency: project.currency), color: FF.onCardSecondary)
                    ResultRow(label: "TOTAL", value: Fmt.money(r.total, currency: project.currency), color: FF.primary)
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Add Line Item")
                    FFTextField(placeholder: "Stove & flue / Hearth / Install", text: $newName)
                    NumberField(label: "Amount", value: $newAmount, unit: project.currency)
                    PrimaryButton(title: "Add Item", icon: "plus") {
                        guard !newName.isEmpty, newAmount > 0 else { return }
                        project.costItems.append(CostItem(name: newName, amount: newAmount))
                        newName = ""; newAmount = 0
                        appState.save()
                    }
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Calculate Cost", icon: "equal.square") {
                    flashToast($saved)
                }
                GhostButton(title: "Currency: \(project.currency)") {
                    cycleCurrency()
                }
            }
            NavCTA("Open Layout Board") { LayoutBoardView(project: $project) }
        }
        .navigationBarTitle("Cost Estimate", displayMode: .inline)
        .saveToast($saved, text: "Estimate ready")
    }

    private func cycleCurrency() {
        let list = ThemeManager.currencies
        if let i = list.firstIndex(of: project.currency) {
            project.currency = list[(i + 1) % list.count]
        } else { project.currency = list[0] }
    }
}

// MARK: - 13 Layout Board

struct LayoutBoardView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let draught = DraughtEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Layout Board", subtitle: "See the whole install in one view.")

            Card {
                LayoutCrossSectionView(items: project.layoutItems,
                                       aboveRidge: project.aboveRidge,
                                       draughtStrength: Double(draught.score))
                    .frame(height: 280)
            }

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    CardLabel(text: "Install Summary")
                    ResultRow(label: "Flue", value: "Ø\(Int(project.chosenDiameter))mm · \(String(format: "%.1f", project.totalHeight))m")
                    ResultRow(label: "Above ridge", value: "\(String(format: "%.1f", project.aboveRidge))m", color: draught.ridgeOK ? FF.ok : FF.danger)
                    ResultRow(label: "Hearth", value: "\(Int(project.hearthWidth))×\(Int(project.hearthDepth))mm")
                    ResultRow(label: "Cowl", value: project.cowlType.rawValue)
                    ResultRow(label: "Draught", value: "\(draught.score)/100 · \(draught.band)", color: draught.verdict.color)
                }
            }

            SecondaryButton(title: "Keep Layout", icon: "checkmark") {
                appState.save(); flashToast($saved)
            }
            NavCTA("Open Stove Detail", icon: "arrow.up.right") { StoveDetailView(project: $project) }
        }
        .navigationBarTitle("Layout Board", displayMode: .inline)
        .saveToast($saved, text: "Layout saved")
    }
}
