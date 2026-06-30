//
//  StoveDetailView.swift
//  FlueFit
//
//  Screen 15 — install "passport" hub. Summary + navigation to every editor.
//

import SwiftUI

struct StoveDetailView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    @State private var showDeleted = false

    var body: some View {
        let safety = SafetyEngine.readiness(project)
        let draught = DraughtEngine.evaluate(project)

        return Screen {
            // Header card
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: project.appliance.icon)
                            .font(.system(size: 26)).foregroundColor(FF.primary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(project.title).font(.ffHeading(18)).foregroundColor(FF.onCard)
                            Text(project.room.isEmpty ? Fmt.date(project.date) : project.room)
                                .font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
                        }
                        Spacer()
                        StatusPill(text: project.status.rawValue, color: project.status.color)
                    }
                    Divider().background(FF.divider)
                    HStack(spacing: 10) {
                        StatTile(value: "\(safety.readiness)%", caption: "Ready", color: HealthEngine.color(safety.readiness))
                        StatTile(value: "Ø\(Int(project.chosenDiameter))", caption: "Flue mm", color: FF.chimney)
                        StatTile(value: draught.band, caption: "Draught", color: draught.verdict.color)
                    }
                }
            }

            // Status picker
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    CardLabel(text: "Status")
                    ChipRow(items: InstallStatus.allCases, label: { $0.rawValue }, selection: $project.status)
                    CardLabel(text: "Priority")
                    ChipRow(items: Priority.allCases, label: { $0.rawValue }, selection: $project.priority)
                    LabeledField(label: "Notes", placeholder: "Site notes…", text: $project.notes)
                }
            }

            SectionHeader(title: "Plan the install", subtitle: "Work through each stage")

            // Grid of stage links
            let stages: [(String, String, AnyView)] = [
                ("Stove Capture", "1", AnyView(StoveCaptureView(project: $project))),
                ("Photo Markup", "2", AnyView(StovePhotoMarkupView(project: $project))),
                ("Flue Sizing", "3", AnyView(FlueSizingView(project: $project))),
                ("Flue Height & Draught", "4", AnyView(FlueHeightDraughtView(project: $project))),
                ("Clearances", "5", AnyView(ClearancesView(project: $project))),
                ("Hearth", "6", AnyView(HearthView(project: $project))),
                ("Liner & Connection", "7", AnyView(LinerConnectionView(project: $project))),
                ("Cowl & Termination", "8", AnyView(CowlTerminationView(project: $project))),
                ("Air Supply", "9", AnyView(AirSupplyView(project: $project))),
                ("Sweeping & Safety", "10", AnyView(SweepingSafetyView(project: $project))),
                ("Material List", "11", AnyView(MaterialListView(project: $project))),
                ("Cost Estimate", "12", AnyView(CostEstimateView(project: $project))),
                ("Layout Board", "13", AnyView(LayoutBoardView(project: $project))),
                ("Defect & Draught Note", "14", AnyView(DefectDraughtNoteView(project: $project))),
                ("Safety Check & Signoff", "16", AnyView(SafetyCheckSignoffView(project: $project))),
                ("Reports & Export", "18", AnyView(ReportsExportView(project: $project)))
            ]

            VStack(spacing: 10) {
                ForEach(0..<stages.count, id: \.self) { i in
                    NavigationLink(destination: stages[i].2) {
                        stageRow(number: stages[i].1, title: stages[i].0)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            // Actions
            VStack(spacing: 10) {
                SecondaryButton(title: "Duplicate Stove", icon: "doc.on.doc") {
                    appState.duplicate(project)
                    presentationMode.wrappedValue.dismiss()
                }
                DangerButton(title: "Delete Stove", icon: "trash") {
                    appState.delete(project)
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .padding(.top, 4)

            Text("Planning estimates only — installation & commissioning by a certified professional. CO alarm mandatory.")
                .font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                .padding(.top, 6)
        }
        .navigationBarTitle("Stove Detail", displayMode: .inline)
    }

    private func stageRow(number: String, title: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9).fill(FF.bgSoft).frame(width: 34, height: 34)
                Text(number).font(.ffCaption(13)).foregroundColor(FF.primary)
            }
            Text(title).font(.ffBody(15)).foregroundColor(FF.onCard)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(FF.onCardInactive).font(.system(size: 13))
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(FF.cardWhite)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FF.cardBorder, lineWidth: 1))
        .cornerRadius(14)
    }
}
