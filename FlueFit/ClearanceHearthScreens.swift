//
//  ClearanceHearthScreens.swift
//  FlueFit
//
//  Screens 05 Clearances to Combustibles, 06 Hearth.
//

import SwiftUI

// MARK: - 05 Clearances

struct ClearancesView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let r = ClearanceEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Clearances to Combustibles", subtitle: "Keep safe distances to walls, beams and floors.")

            Card {
                ClearanceDiagramView(wallOK: r.wallVerdict == .ok,
                                     beamOK: r.beamVerdict == .ok,
                                     shielded: project.heatShield)
                    .frame(height: 180)
            }

            HStack(spacing: 10) {
                StatTile(value: "\(Int(r.requiredWall))", caption: "Wall need mm", color: r.wallVerdict.color)
                StatTile(value: "\(Int(r.requiredBeam))", caption: "Beam need mm", color: r.beamVerdict.color)
                StatTile(value: project.heatShield ? "1.5×" : "3×", caption: "Factor", color: FF.chimney)
            }

            VerdictBanner(verdict: worst(r.wallVerdict, r.beamVerdict), message: r.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    sliderRow(label: "Wall Clearance", value: $project.wallClearance, range: 25...700, step: 25)
                    sliderRow(label: "Beam Clearance", value: $project.beamClearance, range: 50...900, step: 25)
                    ToggleRow(title: "Floor Protection", isOn: $project.floorProtection)
                    ToggleRow(title: "Heat Shield (ventilated)", isOn: $project.heatShield)
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Set Clearances", icon: "checkmark") {
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Reset") {
                    project.wallClearance = 150; project.beamClearance = 400
                }
            }

            NavCTA("Open Hearth") { HearthView(project: $project) }
        }
        .navigationBarTitle("Clearances", displayMode: .inline)
        .saveToast($saved, text: "Clearances saved")
    }

    private func worst(_ a: Verdict, _ b: Verdict) -> Verdict {
        let order: [Verdict] = [.danger, .attention, .ok]
        for v in order { if a == v || b == v { return v } }
        return .ok
    }

    private func sliderRow(label: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                CardLabel(text: label)
                Spacer()
                Text("\(Int(value.wrappedValue)) mm").font(.ffCaption(12)).foregroundColor(FF.primary)
            }
            Slider(value: value, in: range, step: step).accentColor(FF.primary)
        }
    }
}

// MARK: - 06 Hearth

struct HearthView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        let r = HearthEngine.evaluate(project)
        return Screen {
            SectionHeader(title: "Hearth", subtitle: "Size the non-combustible hearth and front projection.")

            Card {
                HStack(spacing: 16) {
                    HearthDiagramView(width: project.hearthWidth, depth: project.hearthDepth,
                                      frontProjection: project.frontProjection, ok: r.verdict == .ok)
                        .frame(width: 130, height: 130)
                    VStack(alignment: .leading, spacing: 8) {
                        ResultRow(label: "Footprint", value: Fmt.area_m2(r.area), color: FF.secondary)
                        checkLine("Size ≥ 840mm", r.sizeOK)
                        checkLine("Thick ≥ 125mm", r.thicknessOK)
                        checkLine("Front ≥ 300mm", r.projectionOK)
                    }
                }
            }

            VerdictBanner(verdict: r.verdict, message: r.message)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        NumberField(label: "Width", value: $project.hearthWidth, unit: "mm")
                        NumberField(label: "Depth", value: $project.hearthDepth, unit: "mm")
                    }
                    HStack(spacing: 12) {
                        NumberField(label: "Thickness", value: $project.hearthThickness, unit: "mm")
                        NumberField(label: "Front Proj.", value: $project.frontProjection, unit: "mm")
                    }
                    CardLabel(text: "Material")
                    ChipRow(items: HearthMaterial.allCases, label: { $0.rawValue }, selection: $project.hearthMaterial)
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Set Hearth", icon: "checkmark") {
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Min Spec") {
                    project.hearthWidth = 840; project.hearthDepth = 840
                    project.hearthThickness = 125; project.frontProjection = 300
                }
            }

            NavCTA("Open Liner & Connect") { LinerConnectionView(project: $project) }
        }
        .navigationBarTitle("Hearth", displayMode: .inline)
        .saveToast($saved, text: "Hearth saved")
    }

    private func checkLine(_ text: String, _ ok: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(ok ? FF.ok : FF.danger).font(.system(size: 13))
            Text(text).font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
        }
    }
}
