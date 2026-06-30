//
//  Engines.swift
//  FlueFit
//
//  Pure calculation engines — the "draught & safety" core.
//  Approximate, planning-grade rules (UK/EU stove conventions).
//  NOT a substitute for a certified installer; see disclaimer.
//

import SwiftUI

// MARK: - Shared verdict

enum Verdict: String {
    case ok = "OK"
    case attention = "Check"
    case danger = "Unsafe"
    var color: Color {
        switch self {
        case .ok: return FF.ok
        case .attention: return FF.attention
        case .danger: return FF.danger
        }
    }
    var icon: String {
        switch self {
        case .ok: return "checkmark.seal.fill"
        case .attention: return "exclamationmark.triangle.fill"
        case .danger: return "xmark.octagon.fill"
        }
    }
}

// MARK: - 1. Flue sizing

enum FlueClass: String { case min = "Min Diameter", standard = "Standard", oversize = "Oversize" }

struct FlueSizingResult {
    var minDiameter: Double      // mm
    var verdict: Verdict
    var flueClass: FlueClass
    var message: String
}

enum FlueSizingEngine {
    /// Minimum flue diameter must never be smaller than the appliance outlet.
    static func minDiameter(appliance: ApplianceType, fuel: FuelType, outputKW: Double, outlet: Double) -> Double {
        switch appliance {
        case .openFire:
            // ~ 1/10 of opening area -> use a conservative 200mm minimum
            return max(200, outlet)
        case .woodStove:
            // DEFRA wood stoves commonly 125mm; <=20kW
            let base = outputKW > 20 ? 175.0 : 125.0
            return max(base, outlet)
        case .multiFuel:
            // Solid mineral fuels: 150mm minimum is common practice
            return max(150, outlet)
        }
    }

    static func evaluate(_ p: StoveProject) -> FlueSizingResult {
        let minD = minDiameter(appliance: p.appliance, fuel: p.fuel, outputKW: p.outputKW, outlet: p.outletDiameter)
        let chosen = p.chosenDiameter
        if chosen < p.outletDiameter {
            return FlueSizingResult(minDiameter: minD, verdict: .danger, flueClass: .min,
                message: "Flue is narrower than the \(Int(p.outletDiameter))mm outlet — never reduce below the spigot.")
        }
        if chosen < minD {
            return FlueSizingResult(minDiameter: minD, verdict: .danger, flueClass: .min,
                message: "Undersized: needs at least \(Int(minD))mm for this appliance.")
        }
        if chosen >= minD + 75 {
            return FlueSizingResult(minDiameter: minD, verdict: .attention, flueClass: .oversize,
                message: "Oversized flue can run cold and cause tar/condensation. Consider \(Int(minD))mm.")
        }
        return FlueSizingResult(minDiameter: minD, verdict: .ok, flueClass: .standard,
            message: "Good match — \(Int(chosen))mm meets the \(Int(minD))mm minimum.")
    }
}

// MARK: - 2. Draught & height

struct DraughtResult {
    var score: Int               // 0...100
    var verdict: Verdict
    var minHeight: Double        // m
    var requiredAboveRidge: Double // m
    var ridgeOK: Bool
    var message: String
    var band: String
}

enum DraughtEngine {
    static let minFlueHeight: Double = 4.5   // m, appliance to terminal

    /// Above-ridge requirement: within 600mm of ridge -> >= 600mm above ridge,
    /// otherwise >= 1000mm above the roof penetration.
    static func requiredAboveRidge(withinRidge: Bool) -> Double {
        withinRidge ? 0.6 : 1.0
    }

    static func evaluate(_ p: StoveProject) -> DraughtResult {
        let minH = minFlueHeight
        let reqRidge = requiredAboveRidge(withinRidge: p.withinRidge)
        let ridgeOK = p.aboveRidge >= reqRidge

        // Height factor
        var score = 0.0
        let heightRatio = min(p.totalHeight / minH, 1.4)
        score += heightRatio * 55                      // up to ~77

        // Diameter match factor
        let sizing = FlueSizingEngine.evaluate(p)
        switch sizing.verdict {
        case .ok: score += 25
        case .attention: score += 14
        case .danger: score += 4
        }

        // Ridge factor
        score += ridgeOK ? 20 : 6
        let finalScore = max(0, min(100, Int(score.rounded())))

        var verdict: Verdict = .ok
        var band = "Strong"
        if finalScore < 45 { verdict = .danger; band = "Weak" }
        else if finalScore < 70 { verdict = .attention; band = "Moderate" }

        var msg = ""
        if p.totalHeight < minH {
            msg = "Below \(fmt(minH))m minimum — risk of smoking back. Increase height."
        } else if !ridgeOK {
            msg = "Terminal too low — raise to \(fmt(reqRidge))m above the ridge to avoid downdraught."
        } else {
            msg = "Good draught: \(fmt(p.totalHeight))m flue, \(fmt(p.aboveRidge))m above ridge."
        }

        return DraughtResult(score: finalScore, verdict: verdict, minHeight: minH,
                             requiredAboveRidge: reqRidge, ridgeOK: ridgeOK, message: msg, band: band)
    }

    private static func fmt(_ d: Double) -> String {
        d == d.rounded() ? String(Int(d)) : String(format: "%.1f", d)
    }
}

// MARK: - 3. Clearances

struct ClearanceResult {
    var requiredWall: Double     // mm
    var requiredBeam: Double     // mm
    var wallVerdict: Verdict
    var beamVerdict: Verdict
    var message: String
    var shieldReduction: Double  // factor applied
}

enum ClearanceEngine {
    static func evaluate(_ p: StoveProject) -> ClearanceResult {
        // Single-wall connector ~ 3x diameter; ventilated heat shield -> ~1.5x (a 2/3 reduction approx)
        let factor = p.heatShield ? 1.5 : 3.0
        let reqWall = max(p.chosenDiameter * factor, p.heatShield ? 50 : 150)
        let reqBeam = max(p.chosenDiameter * factor, 300)

        let wallV: Verdict = verdict(have: p.wallClearance, need: reqWall)
        let beamV: Verdict = verdict(have: p.beamClearance, need: reqBeam)

        var msg: String
        if wallV == .danger || beamV == .danger {
            msg = "Too close to combustibles — add a ventilated heat shield or increase the gap."
        } else if wallV == .attention || beamV == .attention {
            msg = "Marginal clearance — verify against the appliance data plate."
        } else {
            msg = p.heatShield ? "Shielded clearances met — safe with the heat shield in place."
                               : "Clearances met without shielding."
        }
        return ClearanceResult(requiredWall: reqWall, requiredBeam: reqBeam,
                               wallVerdict: wallV, beamVerdict: beamV,
                               message: msg, shieldReduction: factor)
    }

    private static func verdict(have: Double, need: Double) -> Verdict {
        if have >= need { return .ok }
        if have >= need * 0.85 { return .attention }
        return .danger
    }
}

// MARK: - 4. Hearth

struct HearthResult {
    var verdict: Verdict
    var sizeOK: Bool
    var thicknessOK: Bool
    var projectionOK: Bool
    var area: Double             // m²
    var message: String
    static let minSide: Double = 840
    static let minThickness: Double = 125
    static let minFront: Double = 300
    static let minSideGap: Double = 150
}

enum HearthEngine {
    static func evaluate(_ p: StoveProject) -> HearthResult {
        let sizeOK = p.hearthWidth >= HearthResult.minSide && p.hearthDepth >= HearthResult.minSide
        let thicknessOK = p.hearthThickness >= HearthResult.minThickness
        let projectionOK = p.frontProjection >= HearthResult.minFront
        let area = (p.hearthWidth / 1000) * (p.hearthDepth / 1000)

        let allOK = sizeOK && thicknessOK && projectionOK
        let verdict: Verdict = allOK ? .ok : (sizeOK || thicknessOK ? .attention : .danger)

        var msg: String
        if !sizeOK {
            msg = "Hearth below \(Int(HearthResult.minSide))×\(Int(HearthResult.minSide))mm minimum footprint."
        } else if !thicknessOK {
            msg = "Constructional hearth should be ≥\(Int(HearthResult.minThickness))mm thick for solid fuel."
        } else if !projectionOK {
            msg = "Need ≥\(Int(HearthResult.minFront))mm in front of the door for spark protection."
        } else {
            msg = "Hearth meets size, thickness and projection minimums."
        }
        return HearthResult(verdict: verdict, sizeOK: sizeOK, thicknessOK: thicknessOK,
                            projectionOK: projectionOK, area: area, message: msg)
    }
}

// MARK: - 5. Liner

struct LinerResult {
    var recommendedSize: Double
    var grade: String
    var verdict: Verdict
    var message: String
}

enum LinerEngine {
    static func evaluate(_ p: StoveProject) -> LinerResult {
        let rec = max(p.outletDiameter, p.chosenDiameter)
        let grade = p.fuel == .wood ? "316-grade (seasoned wood)" : "904-grade (coal / smokeless)"
        var verdict: Verdict = .ok
        var msg = "Liner ≥\(Int(rec))mm with \(grade)."
        if p.linerSize < rec {
            verdict = .danger
            msg = "Liner is smaller than the flue — use at least \(Int(rec))mm."
        } else if !p.registerPlate || !p.sweepingAccess {
            verdict = .attention
            msg = "Fit a register plate and keep sweeping access for safe servicing."
        }
        return LinerResult(recommendedSize: rec, grade: grade, verdict: verdict, message: msg)
    }
}

// MARK: - 6. Cowl

struct CowlResult {
    var recommended: CowlType
    var verdict: Verdict
    var message: String
}

enum CowlEngine {
    static func evaluate(_ p: StoveProject) -> CowlResult {
        let rec: CowlType = p.fuel == .wood ? .birdGuard : .antiDowndraught
        var verdict: Verdict = .ok
        var msg = "Fit a rain/bird guard; add an anti-downdraught cowl if turbulence is present."
        if p.cowlType == .none {
            verdict = .attention
            msg = "No cowl set — at minimum add a rain cap and bird guard."
        }
        if !p.antiDowndraught && !p.withinRidge {
            verdict = .attention
            msg = "Terminal away from the ridge — an anti-downdraught cowl helps stabilise draught."
        }
        return CowlResult(recommended: rec, verdict: verdict, message: msg)
    }
}

// MARK: - 7. Air supply

struct AirResult {
    var requiredArea: Double     // mm²
    var verdict: Verdict
    var message: String
}

enum AirSupplyEngine {
    /// Permanent air vent: 550 mm²/kW above 5kW for normal rooms,
    /// full 550 mm²/kW for sealed / airtight construction.
    static func requiredArea(outputKW: Double, sealed: Bool) -> Double {
        if sealed { return 550 * outputKW }
        let over = max(0, outputKW - 5)
        return 550 * over
    }

    static func evaluate(_ p: StoveProject) -> AirResult {
        let need = requiredArea(outputKW: p.outputKW, sealed: p.roomSealed)
        var verdict: Verdict = .ok
        var msg: String
        if need == 0 {
            msg = "No permanent vent required (≤5kW, non-sealed room) — still ensure adequate air."
        } else if p.airVentArea >= need {
            msg = "Air vent of \(Int(p.airVentArea))mm² meets the \(Int(need))mm² requirement."
        } else {
            verdict = .attention
            msg = "Provide a permanent vent of at least \(Int(need))mm² for combustion air."
        }
        return AirResult(requiredArea: need, verdict: verdict, message: msg)
    }
}

// MARK: - 8. Material list

enum MaterialEngine {
    static func list(_ p: StoveProject) -> [String] {
        var items: [String] = []
        items.append("Flue / liner — \(Int(max(p.chosenDiameter, p.linerSize)))mm")
        items.append("Cowl — \(p.cowlType.rawValue)")
        if p.registerPlate { items.append("Register plate") }
        items.append("Hearth — \(p.hearthMaterial.rawValue) \(Int(p.hearthWidth))×\(Int(p.hearthDepth))mm")
        if p.heatShield { items.append("Heat shield (ventilated)") }
        items.append(p.coAlarm ? "CO alarm" : "CO alarm — REQUIRED")
        items.append("Fire cement / sealant")
        items.append("Flue brackets & support")
        if AirSupplyEngine.evaluate(p).requiredArea > 0 {
            items.append("Air vent — \(Int(AirSupplyEngine.evaluate(p).requiredArea))mm²")
        }
        return items
    }
}

// MARK: - 9. Cost

struct CostResult {
    var subtotal: Double
    var reserve: Double
    var total: Double
    var lines: [CostItem]
}

enum CostEngine {
    static func evaluate(_ p: StoveProject) -> CostResult {
        let lines = p.costItems
        let subtotal = lines.reduce(0) { $0 + $1.amount }
        let reserve = subtotal * 0.10
        return CostResult(subtotal: subtotal, reserve: reserve, total: subtotal + reserve, lines: lines)
    }
}

// MARK: - 10. Safety & readiness

struct SafetyResult {
    var readiness: Int           // 0...100
    var verdict: Verdict
    var sweepPerYear: Int
    var checks: [(String, Bool)]
    var message: String
}

enum SafetyEngine {
    static func recommendedSweep(fuel: FuelType) -> Int {
        switch fuel {
        case .wood, .smokeless: return 1
        case .coal, .multi: return 2
        }
    }

    /// Overall install readiness from the key safety dimensions.
    static func readiness(_ p: StoveProject) -> SafetyResult {
        let flue = FlueSizingEngine.evaluate(p).verdict
        let draught = DraughtEngine.evaluate(p).verdict
        let clear = ClearanceEngine.evaluate(p)
        let hearth = HearthEngine.evaluate(p).verdict
        let air = AirSupplyEngine.evaluate(p).verdict

        var checks: [(String, Bool)] = []
        checks.append(("Flue sized to appliance", flue == .ok))
        checks.append(("Draught & height OK", draught == .ok))
        checks.append(("Clearances safe", clear.wallVerdict == .ok && clear.beamVerdict == .ok))
        checks.append(("Hearth adequate", hearth == .ok))
        checks.append(("Combustion air", air == .ok))
        checks.append(("CO alarm fitted", p.coAlarm))

        let passed = checks.filter { $0.1 }.count
        let readiness = Int((Double(passed) / Double(checks.count) * 100).rounded())

        var verdict: Verdict = .ok
        if !p.coAlarm || readiness < 50 { verdict = .danger }
        else if readiness < 85 { verdict = .attention }

        let msg = p.coAlarm
            ? "\(passed)/\(checks.count) key checks passed."
            : "CO alarm is mandatory — fit and test before commissioning."

        return SafetyResult(readiness: readiness, verdict: verdict,
                            sweepPerYear: recommendedSweep(fuel: p.fuel),
                            checks: checks, message: msg)
    }
}

// MARK: - Project health (used on the Stoves list)

enum HealthEngine {
    static func health(_ p: StoveProject) -> Int {
        SafetyEngine.readiness(p).readiness
    }
    static func color(_ pct: Int) -> Color {
        if pct >= 85 { return FF.ok }
        if pct >= 50 { return FF.attention }
        return FF.danger
    }
}
