//
//  FlueScreens.swift
//  FlueFit
//
//  Screens 03 Flue Sizing, 04 Flue Height & Draught, 07 Liner,
//  08 Cowl & Termination, 09 Air Supply.
//

import SwiftUI

// MARK: - 03 Flue Sizing

struct FlueSizingView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let result = FlueSizingEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Flue Sizing", subtitle: "Size the flue to the appliance — never below the spigot.")

            Card {
                HStack(spacing: 16) {
                    FlueDiagramView(outlet: project.outletDiameter,
                                    chosen: project.chosenDiameter, verdict: result.verdict)
                        .frame(width: 90, height: 150)
                    VStack(alignment: .leading, spacing: 8) {
                        ResultRow(label: "Min diameter", value: "\(Int(result.minDiameter)) mm", color: FF.chimney)
                        ResultRow(label: "Outlet (spigot)", value: "\(Int(project.outletDiameter)) mm")
                        ResultRow(label: "Chosen", value: "\(Int(project.chosenDiameter)) mm", color: result.verdict.color)
                        StatusPill(text: result.flueClass.rawValue, color: result.verdict.color)
                    }
                }
            }

            VerdictBanner(verdict: result.verdict, message: result.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    NumberField(label: "Appliance Output", value: $project.outputKW, unit: "kW")
                    CardLabel(text: "Outlet / Spigot Size")
                    ChipRow(items: [100.0, 125.0, 150.0, 175.0, 200.0],
                            label: { "\(Int($0)) mm" }, selection: $project.outletDiameter)
                    CardLabel(text: "Chosen Flue Diameter")
                    ChipRow(items: [100.0, 125.0, 150.0, 175.0, 200.0, 225.0],
                            label: { "\(Int($0)) mm" }, selection: $project.chosenDiameter)
                    LabeledField(label: "Note", placeholder: "Connector / adaptor notes…", text: $project.notes)
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Size Flue", icon: "checkmark") {
                    if project.status == .planning { project.status = .inProgress }
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Clear") {
                    project.chosenDiameter = project.outletDiameter
                }
            }

            NavCTA("Open Flue Height") { FlueHeightDraughtView(project: $project) }
        }
        .navigationBarTitle("Flue Sizing", displayMode: .inline)
        .saveToast($saved, text: "Flue sizing saved")
    }
}

// MARK: - 04 Flue Height & Draught

struct FlueHeightDraughtView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let d = DraughtEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Flue Height & Draught", subtitle: "Set height for draught and above the ridge.")

            Card {
                HStack(spacing: 18) {
                    DraughtIndicatorView(strength: Double(d.score))
                        .frame(width: 64, height: 170)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(d.score)").font(.ffNumber(40)).foregroundColor(d.verdict.color)
                        Text("DRAUGHT · \(d.band.uppercased())").font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
                        ResultRow(label: "Min height", value: "\(String(format: "%.1f", d.minHeight)) m")
                        ResultRow(label: "Above ridge ≥", value: "\(String(format: "%.1f", d.requiredAboveRidge)) m",
                                  color: d.ridgeOK ? FF.ok : FF.danger)
                    }
                }
            }

            VerdictBanner(verdict: d.verdict, message: d.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    sliderRow(label: "Total Height", value: $project.totalHeight, range: 2.5...8, step: 0.1, unit: "m")
                    sliderRow(label: "Above Ridge", value: $project.aboveRidge, range: 0...1.5, step: 0.05, unit: "m")
                    sliderRow(label: "Distance from Roof", value: $project.distanceFromRoof, range: 0...4, step: 0.1, unit: "m")
                    ToggleRow(title: "Terminal within 600mm of ridge", isOn: $project.withinRidge)
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Check Draught", icon: "wind") {
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Reset") {
                    project.totalHeight = 4.5; project.aboveRidge = 0.6
                }
            }

            NavCTA("Open Clearances") { ClearancesView(project: $project) }
        }
        .navigationBarTitle("Flue Height", displayMode: .inline)
        .saveToast($saved, text: "Height saved")
    }

    private func sliderRow(label: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                CardLabel(text: label)
                Spacer()
                Text("\(String(format: "%.1f", value.wrappedValue)) \(unit)")
                    .font(.ffCaption(12)).foregroundColor(FF.primary)
            }
            Slider(value: value, in: range, step: step).accentColor(FF.primary)
        }
    }
}

// MARK: - 07 Liner & Connection

struct LinerConnectionView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let r = LinerEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Liner & Connection", subtitle: "Line the chimney and connect with sweeping access.")

            VerdictBanner(verdict: r.verdict, message: r.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ResultRow(label: "Recommended liner", value: "≥ \(Int(r.recommendedSize)) mm", color: FF.chimney)
                    ResultRow(label: "Grade", value: r.grade)
                    Divider().background(FF.divider)
                    CardLabel(text: "Liner Size")
                    ChipRow(items: [100.0, 125.0, 150.0, 175.0],
                            label: { "\(Int($0)) mm" }, selection: $project.linerSize)
                    ToggleRow(title: "Register Plate", isOn: $project.registerPlate)
                    ToggleRow(title: "Sweeping Access", isOn: $project.sweepingAccess)
                    ToggleRow(title: "Sealed / gas-tight", isOn: $project.linerSealed)
                }
            }

            SecondaryButton(title: "Set Liner", icon: "checkmark") {
                appState.save(); flashToast($saved)
            }
            NavCTA("Open Cowl & Termination") { CowlTerminationView(project: $project) }
        }
        .navigationBarTitle("Liner", displayMode: .inline)
        .saveToast($saved, text: "Liner saved")
    }
}

// MARK: - 08 Cowl & Termination

struct CowlTerminationView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let r = CowlEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Cowl & Termination", subtitle: "Top the flue with the right cowl.")

            Card {
                HStack {
                    Image(systemName: "umbrella.fill").font(.system(size: 30)).foregroundColor(FF.secondary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Recommended").font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
                        Text(r.recommended.rawValue).font(.ffHeading(16)).foregroundColor(FF.onCard)
                    }
                    Spacer()
                }
            }

            VerdictBanner(verdict: r.verdict, message: r.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Cowl Type")
                    ChipRow(items: CowlType.allCases, label: { $0.rawValue }, selection: $project.cowlType)
                    ToggleRow(title: "Rain / Bird Guard", isOn: $project.rainBirdGuard)
                    ToggleRow(title: "Anti-Downdraught", isOn: $project.antiDowndraught)
                }
            }

            SecondaryButton(title: "Set Cowl", icon: "checkmark") {
                appState.save(); flashToast($saved)
            }
            NavCTA("Open Air Supply") { AirSupplyView(project: $project) }
        }
        .navigationBarTitle("Cowl", displayMode: .inline)
        .saveToast($saved, text: "Cowl saved")
    }
}

// MARK: - 09 Air Supply

struct AirSupplyView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let r = AirSupplyEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Air Supply", subtitle: "Provide combustion air for stable burning.")

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "wind").font(.system(size: 26)).foregroundColor(FF.chimney)
                        VStack(alignment: .leading) {
                            Text("Required vent area").font(.ffCaption(10)).foregroundColor(FF.onCardSecondary)
                            Text(r.requiredArea == 0 ? "None required" : Fmt.area_mm2(r.requiredArea))
                                .font(.ffHeading(18)).foregroundColor(FF.onCard)
                        }
                        Spacer()
                    }
                }
            }

            VerdictBanner(verdict: r.verdict, message: r.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ToggleRow(title: "Room Sealed / Airtight?", isOn: $project.roomSealed)
                    NumberField(label: "Air Vent Area", value: $project.airVentArea, unit: "mm²")
                    LabeledField(label: "Source", placeholder: "External wall / floor void", text: $project.airSource)
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Set Air", icon: "checkmark") {
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Use Required") {
                    project.airVentArea = r.requiredArea
                }
            }
            NavCTA("Open Sweeping & Safety") { SweepingSafetyView(project: $project) }
        }
        .navigationBarTitle("Air Supply", displayMode: .inline)
        .saveToast($saved, text: "Air supply saved")
    }
}
