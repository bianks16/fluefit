//
//  CaptureScreens.swift
//  FlueFit
//
//  Screens 01 Stove Capture, 02 Stove Photo Markup, 14 Defect & Draught Note.
//

import SwiftUI

// MARK: - 01 Stove Capture

struct StoveCaptureView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var saved = false

    var body: some View {
        Screen {
            SectionHeader(title: "Stove Capture", subtitle: "Enter the appliance output and fuel.")

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    LabeledField(label: "Project / Stove", placeholder: "Living Room Stove", text: $project.title)
                    LabeledField(label: "Room", placeholder: "Where is it?", text: $project.room)
                    CardLabel(text: "Appliance")
                    ChipRow(items: ApplianceType.allCases, label: { $0.rawValue }, selection: $project.appliance)
                    CardLabel(text: "Fuel")
                    ChipRow(items: FuelType.allCases, label: { $0.rawValue }, selection: $project.fuel)
                    NumberField(label: "Output", value: $project.outputKW, unit: "kW")
                    HStack(spacing: 12) {
                        NumberField(label: "Outlet Size", value: $project.outletDiameter, unit: "mm")
                        NumberField(label: "Tolerance", value: $project.tolerance, unit: "%")
                    }
                }
            }

            HStack(spacing: 10) {
                SecondaryButton(title: "Lock Stove", icon: "lock.fill") {
                    if project.status == .planning { project.status = .inProgress }
                    appState.save(); flashToast($saved)
                }
                GhostButton(title: "Clear Fields") {
                    project.title = "New Stove"; project.room = ""; project.outputKW = 5
                }
            }

            NavCTA("Open Flue Sizing") { FlueSizingView(project: $project) }
        }
        .navigationBarTitle("Stove Capture", displayMode: .inline)
        .saveToast($saved, text: "Stove locked")
    }
}

// MARK: - 02 Stove Photo Markup

struct StovePhotoMarkupView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var showPicker = false
    @State private var saved = false
    @State private var newLabel = ""
    @State private var newSeverity = 2

    var body: some View {
        Screen {
            SectionHeader(title: "Stove Photo Markup", subtitle: "Photo the spot and mark beams and exit.")

            Card {
                VStack(spacing: 12) {
                    ZStack {
                        if let data = project.photo, let img = UIImage(data: data) {
                            GeometryReader { geo in
                                ZStack {
                                    Image(uiImage: img).resizable().scaledToFill()
                                        .frame(width: geo.size.width, height: geo.size.height)
                                        .clipped()
                                    ForEach(project.markups) { m in
                                        markPin(m)
                                            .position(x: m.x * geo.size.width, y: m.y * geo.size.height)
                                    }
                                }
                                .contentShape(Rectangle())
                                .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                                    addMark(at: v.location, in: geo.size)
                                })
                            }
                            .frame(height: 220)
                            .cornerRadius(12)
                        } else {
                            Button(action: { showPicker = true }) {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 34)).foregroundColor(FF.chimney)
                                    Text("Add Photo").font(.ffBody(14)).foregroundColor(FF.onCardSecondary)
                                }
                                .frame(maxWidth: .infinity).frame(height: 180)
                                .background(FF.cardBlue).cornerRadius(12)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    if project.photo != nil {
                        Text("Tap photo to pin a beam / wall / exit mark")
                            .font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                        HStack(spacing: 10) {
                            GhostButton(title: "Replace") { showPicker = true }
                            GhostButton(title: "Clear Marks") { project.markups = [] }
                        }
                    }
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    CardLabel(text: "New Mark Label")
                    FFTextField(placeholder: "Beam / Wall / Roof exit", text: $newLabel)
                    CardLabel(text: "Severity: \(newSeverity)")
                    Stepper("", value: $newSeverity, in: 1...5).labelsHidden().accentColor(FF.primary)
                    if !project.markups.isEmpty {
                        Divider().background(FF.divider)
                        ForEach(project.markups) { m in
                            HStack {
                                Circle().fill(severityColor(m.severity)).frame(width: 10, height: 10)
                                Text(m.label.isEmpty ? "Mark" : m.label).font(.ffCaption(12)).foregroundColor(FF.onCard)
                                Spacer()
                                Button(action: { project.markups.removeAll { $0.id == m.id } }) {
                                    Image(systemName: "trash").foregroundColor(FF.danger).font(.system(size: 12))
                                }
                            }
                        }
                    }
                }
            }

            SecondaryButton(title: "Keep Markup", icon: "checkmark") {
                appState.save(); flashToast($saved)
            }
            NavCTA("Open Flue Sizing") { FlueSizingView(project: $project) }
        }
        .navigationBarTitle("Photo Markup", displayMode: .inline)
        .saveToast($saved, text: "Markup saved")
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in
                project.photo = img.jpegData(compressionQuality: 0.6)
            }
        }
    }

    private func addMark(at point: CGPoint, in size: CGSize) {
        var m = Markup()
        m.label = newLabel
        m.severity = newSeverity
        m.x = max(0, min(1, point.x / size.width))
        m.y = max(0, min(1, point.y / size.height))
        project.markups.append(m)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func markPin(_ m: Markup) -> some View {
        ZStack {
            Circle().fill(severityColor(m.severity)).frame(width: 20, height: 20)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
            Image(systemName: "mappin").font(.system(size: 9)).foregroundColor(.white)
        }
        .shadow(radius: 3)
    }

    private func severityColor(_ s: Int) -> Color {
        switch s { case 1, 2: return FF.working; case 3: return FF.attention; default: return FF.danger }
    }
}

// MARK: - 14 Defect & Draught Note

struct DefectDraughtNoteView: View {
    @Binding var project: StoveProject
    @EnvironmentObject var appState: AppState
    @State private var showPicker = false
    @State private var saved = false
    @State private var draft = DefectNote()
    @State private var pendingImage: Data? = nil

    var body: some View {
        Screen {
            SectionHeader(title: "Defect & Draught Note", subtitle: "Log smoking back, tar and poor draught.")

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Issue Type")
                    ChipRow(items: DefectType.allCases, label: { $0.rawValue }, selection: $draft.type)
                    CardLabel(text: "Severity: \(draft.severity)")
                    Slider(value: Binding(get: { Double(draft.severity) },
                                          set: { draft.severity = Int($0) }), in: 1...5, step: 1)
                        .accentColor(FF.danger)
                    LabeledField(label: "Fix Action", placeholder: "Raise flue / add air / sweep…", text: $draft.fixAction)
                    LabeledField(label: "Caption", placeholder: "What you saw…", text: $draft.caption)

                    if let data = pendingImage, let img = UIImage(data: data) {
                        Image(uiImage: img).resizable().scaledToFill()
                            .frame(height: 140).clipped().cornerRadius(10)
                    }
                    GhostButton(title: pendingImage == nil ? "Add Photo" : "Replace Photo", icon: "camera") {
                        showPicker = true
                    }
                }
            }

            PrimaryButton(title: "Pin Issue", icon: "mappin.and.ellipse") {
                var note = draft
                note.photo = pendingImage
                note.date = Date()
                project.defects.insert(note, at: 0)
                if note.severity >= 4 { project.status = .readyCheck }
                appState.save()
                draft = DefectNote(); pendingImage = nil
                flashToast($saved)
            }

            if !project.defects.isEmpty {
                SectionHeader(title: "Logged Issues", subtitle: "\(project.defects.count) recorded")
                ForEach(project.defects) { note in
                    Card {
                        HStack(spacing: 12) {
                            if let d = note.photo, let img = UIImage(data: d) {
                                Image(uiImage: img).resizable().scaledToFill()
                                    .frame(width: 48, height: 48).clipped().cornerRadius(8)
                            } else {
                                Image(systemName: "exclamationmark.bubble.fill")
                                    .foregroundColor(FF.danger).font(.system(size: 22)).frame(width: 48)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(note.type.rawValue).font(.ffHeading(14)).foregroundColor(FF.onCard)
                                Text(note.caption.isEmpty ? Fmt.date(note.date) : note.caption)
                                    .font(.ffCaption(11)).foregroundColor(FF.onCardSecondary).lineLimit(1)
                            }
                            Spacer()
                            StatusPill(text: "S\(note.severity)",
                                       color: note.severity >= 4 ? FF.danger : FF.attention)
                            Button(action: { project.defects.removeAll { $0.id == note.id } }) {
                                Image(systemName: "trash").foregroundColor(FF.danger).font(.system(size: 13))
                            }
                        }
                    }
                }
            }

            NavCTA("Open Stove Detail", icon: "arrow.up.right") { StoveDetailView(project: $project) }
        }
        .navigationBarTitle("Defect Note", displayMode: .inline)
        .saveToast($saved, text: "Issue pinned")
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in pendingImage = img.jpegData(compressionQuality: 0.6) }
        }
    }
}
