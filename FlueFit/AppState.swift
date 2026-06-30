//
//  AppState.swift
//  FlueFit
//
//  App-wide store. Holds all stove projects + reminders, persists to
//  UserDefaults as JSON. ObservableObject so every screen reacts.
//

import SwiftUI
import Combine

final class AppState: ObservableObject {
    @Published var projects: [StoveProject] = [] { didSet { scheduleSave() } }
    @Published var reminders: [ReminderItem] = [] { didSet { scheduleSave() } }

    private let projectsKey = "fluefit.state.v1"
    private let remindersKey = "fluefit.reminders.v1"
    private var saveCancellable: AnyCancellable?
    private var pendingSave = false

    init() {
        load()
    }

    // MARK: - CRUD: projects

    func add(_ project: StoveProject) {
        projects.insert(project, at: 0)
    }

    func update(_ project: StoveProject) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx] = project
        }
    }

    func delete(_ project: StoveProject) {
        projects.removeAll { $0.id == project.id }
    }

    func duplicate(_ project: StoveProject) {
        var copy = project
        copy.id = UUID()
        copy.title = project.title + " (copy)"
        copy.date = Date()
        copy.status = .planning
        copy.signature = nil
        copy.approvedDate = nil
        projects.insert(copy, at: 0)
    }

    func binding(for project: StoveProject) -> Binding<StoveProject> {
        Binding(
            get: { self.projects.first(where: { $0.id == project.id }) ?? project },
            set: { self.update($0) }
        )
    }

    // MARK: - CRUD: reminders

    func addReminder(_ r: ReminderItem) {
        reminders.insert(r, at: 0)
        NotificationManager.shared.schedule(r)
    }

    func deleteReminder(_ r: ReminderItem) {
        NotificationManager.shared.cancel(r)
        reminders.removeAll { $0.id == r.id }
    }

    // MARK: - Persistence

    private func scheduleSave() {
        guard !pendingSave else { return }
        pendingSave = true
        saveCancellable = Just(())
            .delay(for: .seconds(0.4), scheduler: RunLoop.main)
            .sink { [weak self] in
                self?.save()
                self?.pendingSave = false
            }
    }

    func save() {
        let enc = JSONEncoder()
        if let data = try? enc.encode(projects) {
            UserDefaults.standard.set(data, forKey: projectsKey)
        }
        if let data = try? enc.encode(reminders) {
            UserDefaults.standard.set(data, forKey: remindersKey)
        }
    }

    private func load() {
        let dec = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? dec.decode([StoveProject].self, from: data) {
            projects = decoded
        }
        if let data = UserDefaults.standard.data(forKey: remindersKey),
           let decoded = try? dec.decode([ReminderItem].self, from: data) {
            reminders = decoded
        }
    }

    func resetAll() {
        for r in reminders { NotificationManager.shared.cancel(r) }
        projects = []
        reminders = []
        save()
    }

    // MARK: - Sample data

    static func sampleProject() -> StoveProject {
        var p = StoveProject()
        p.title = "Living Room Wood Stove"
        p.room = "Living Room"
        p.appliance = .woodStove
        p.fuel = .wood
        p.outputKW = 8
        p.outletDiameter = 125
        p.chosenDiameter = 125
        p.tolerance = 5
        p.totalHeight = 5.0
        p.aboveRidge = 0.7
        p.distanceFromRoof = 2.4
        p.withinRidge = true
        p.wallClearance = 450
        p.beamClearance = 450
        p.floorProtection = true
        p.heatShield = true
        p.hearthWidth = 1000
        p.hearthDepth = 900
        p.hearthThickness = 125
        p.frontProjection = 350
        p.hearthMaterial = .slate
        p.linerSize = 125
        p.registerPlate = true
        p.sweepingAccess = true
        p.linerSealed = true
        p.cowlType = .birdGuard
        p.rainBirdGuard = true
        p.antiDowndraught = false
        p.roomSealed = false
        p.airVentArea = 1650
        p.airSource = "External wall vent"
        p.sweepPerYear = 1
        p.coAlarm = true
        p.status = .inProgress
        p.priority = .normal
        p.currency = "£"
        p.costItems = [
            CostItem(name: "Wood stove (8kW)", amount: 1200),
            CostItem(name: "Flue / liner kit", amount: 650),
            CostItem(name: "Slate hearth", amount: 280),
            CostItem(name: "Installation labour", amount: 900)
        ]
        p.layoutItems = [
            LayoutItem(kind: "Stove", x: 0.5, y: 0.7),
            LayoutItem(kind: "Hearth", x: 0.5, y: 0.85),
            LayoutItem(kind: "Flue", x: 0.5, y: 0.4),
            LayoutItem(kind: "Cowl", x: 0.5, y: 0.12)
        ]
        return p
    }
}
