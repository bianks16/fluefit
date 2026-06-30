//
//  Models.swift
//  FlueFit
//
//  Data model for a stove / chimney / flue installation project.
//  All Codable, persisted as JSON in UserDefaults.
//

import Foundation
import SwiftUI

// MARK: - Enums

enum ApplianceType: String, Codable, CaseIterable, Identifiable {
    case woodStove = "Wood Stove"
    case multiFuel = "Multi-fuel"
    case openFire = "Open Fire"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .woodStove: return "flame.fill"
        case .multiFuel: return "flame"
        case .openFire: return "fireplace.fill"
        }
    }
}

enum FuelType: String, Codable, CaseIterable, Identifiable {
    case wood = "Wood"
    case smokeless = "Smokeless"
    case coal = "Coal"
    case multi = "Multi-fuel"
    var id: String { rawValue }
}

enum InstallStatus: String, Codable, CaseIterable, Identifiable {
    case planning = "Planning"
    case inProgress = "In Progress"
    case readyCheck = "Ready to Check"
    case approved = "Approved"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .planning: return FF.onCardInactive
        case .inProgress: return FF.working
        case .readyCheck: return FF.attention
        case .approved: return FF.ok
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .low: return FF.working
        case .normal: return FF.secondary
        case .high: return FF.danger
        }
    }
}

enum HearthMaterial: String, Codable, CaseIterable, Identifiable {
    case concrete = "Concrete"
    case stone = "Stone"
    case slate = "Slate"
    case glass = "Glass"
    case tile = "Tile"
    var id: String { rawValue }
}

enum CowlType: String, Codable, CaseIterable, Identifiable {
    case none = "None"
    case rainCap = "Rain Cap"
    case birdGuard = "Bird Guard"
    case antiDowndraught = "Anti-Downdraught"
    case spark = "Spark Arrestor"
    var id: String { rawValue }
}

enum DefectType: String, Codable, CaseIterable, Identifiable {
    case smokingBack = "Smoking Back"
    case tar = "Tar / Creosote"
    case poorDraught = "Poor Draught"
    case wallHeat = "Wall Overheating"
    case leak = "Rain / Leak"
    var id: String { rawValue }
}

enum ReminderType: String, Codable, CaseIterable, Identifiable {
    case sweep = "Chimney Sweep"
    case coAlarm = "Check CO Alarm"
    case cowl = "Inspect Cowl / Liner"
    case general = "General Check"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .sweep: return "wind"
        case .coAlarm: return "sensor.tag.radiowaves.forward.fill"
        case .cowl: return "umbrella.fill"
        case .general: return "checkmark.seal.fill"
        }
    }
}

enum RepeatInterval: String, Codable, CaseIterable, Identifiable {
    case once = "Once"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case yearly = "Yearly"
    var id: String { rawValue }
    var seconds: TimeInterval? {
        switch self {
        case .once: return nil
        case .monthly: return 60 * 60 * 24 * 30
        case .quarterly: return 60 * 60 * 24 * 91
        case .yearly: return 60 * 60 * 24 * 365
        }
    }
}

// MARK: - Sub-structs

struct CostItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var amount: Double
}

struct DefectNote: Codable, Identifiable, Hashable {
    var id = UUID()
    var type: DefectType = .poorDraught
    var severity: Int = 3          // 1...5
    var fixAction: String = ""
    var caption: String = ""
    var photo: Data? = nil
    var date: Date = Date()
}

struct Markup: Codable, Identifiable, Hashable {
    var id = UUID()
    var label: String = ""
    var severity: Int = 2          // 1...5
    var x: Double = 0.5            // normalized position on photo
    var y: Double = 0.5
}

struct LayoutItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var kind: String               // "Stove", "Hearth", "Flue", "Cowl", "Beam"
    var x: Double
    var y: Double
}

struct ChecklistItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var done: Bool = false
}

struct ReminderItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var type: ReminderType = .sweep
    var stoveTitle: String = ""
    var fireDate: Date = Date().addingTimeInterval(60 * 60 * 24 * 30)
    var repeatInterval: RepeatInterval = .yearly
    var notifID: String = UUID().uuidString
}

// MARK: - Main project

struct StoveProject: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String = "New Stove"
    var room: String = ""
    var date: Date = Date()
    var status: InstallStatus = .planning
    var priority: Priority = .normal

    // 01 / 03 Appliance + flue sizing
    var appliance: ApplianceType = .woodStove
    var fuel: FuelType = .wood
    var outputKW: Double = 5
    var outletDiameter: Double = 125    // mm — appliance spigot
    var tolerance: Double = 5           // %
    var chosenDiameter: Double = 125    // mm

    // 04 Flue height & draught
    var totalHeight: Double = 4.5       // m
    var aboveRidge: Double = 0.6        // m
    var distanceFromRoof: Double = 2.3  // m horizontal to roof
    var withinRidge: Bool = true        // terminal within 600mm of ridge

    // 02 Photo + markups
    var photo: Data? = nil
    var markups: [Markup] = []

    // 05 Clearances (mm)
    var wallClearance: Double = 150
    var beamClearance: Double = 400
    var floorProtection: Bool = true
    var heatShield: Bool = false

    // 06 Hearth (mm)
    var hearthWidth: Double = 840
    var hearthDepth: Double = 840
    var hearthThickness: Double = 125
    var frontProjection: Double = 300
    var hearthMaterial: HearthMaterial = .concrete

    // 07 Liner & connection
    var linerSize: Double = 125         // mm
    var registerPlate: Bool = true
    var sweepingAccess: Bool = true
    var linerSealed: Bool = true

    // 08 Cowl & termination
    var cowlType: CowlType = .rainCap
    var rainBirdGuard: Bool = true
    var antiDowndraught: Bool = false

    // 09 Air supply
    var roomSealed: Bool = false
    var airVentArea: Double = 0         // mm² (computed/entered)
    var airSource: String = "External wall"

    // 10 Sweeping & safety
    var sweepPerYear: Int = 1
    var coAlarm: Bool = false
    var safetyChecks: [ChecklistItem] = StoveProject.defaultChecks()

    // 12 Cost
    var costItems: [CostItem] = []
    var currency: String = "£"

    // 13 Layout
    var layoutItems: [LayoutItem] = []

    // 14 Defects
    var defects: [DefectNote] = []

    // 16 Signoff
    var signature: Data? = nil
    var approvedDate: Date? = nil
    var notes: String = ""

    static func defaultChecks() -> [ChecklistItem] {
        [
            ChecklistItem(title: "Clearances to combustibles verified"),
            ChecklistItem(title: "Hearth size & thickness OK"),
            ChecklistItem(title: "CO alarm fitted & tested"),
            ChecklistItem(title: "Draught test passed"),
            ChecklistItem(title: "Air supply provided"),
            ChecklistItem(title: "Sweeping access in place")
        ]
    }
}
