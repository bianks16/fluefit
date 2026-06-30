//
//  Formatters.swift
//  FlueFit
//
//  Unit + currency + date formatting helpers.
//

import Foundation

enum LengthUnit: String, CaseIterable, Identifiable {
    case metric = "Metric (mm / m)"
    case imperial = "Imperial (in / ft)"
    var id: String { rawValue }
    var short: String { self == .metric ? "mm" : "in" }
}

enum Fmt {
    static func mm(_ value: Double, unit: LengthUnit) -> String {
        if unit == .imperial {
            let inches = value / 25.4
            return String(format: "%.1f in", inches)
        }
        return value == value.rounded() ? "\(Int(value)) mm" : String(format: "%.0f mm", value)
    }

    static func meters(_ value: Double, unit: LengthUnit) -> String {
        if unit == .imperial {
            let feet = value * 3.28084
            return String(format: "%.1f ft", feet)
        }
        return value == value.rounded() ? "\(Int(value)) m" : String(format: "%.1f m", value)
    }

    static func area_mm2(_ value: Double) -> String {
        "\(Int(value)) mm²"
    }

    static func area_m2(_ value: Double) -> String {
        String(format: "%.2f m²", value)
    }

    static func money(_ value: Double, currency: String) -> String {
        "\(currency)\(String(format: "%.0f", value))"
    }

    static func kw(_ value: Double) -> String {
        value == value.rounded() ? "\(Int(value)) kW" : String(format: "%.1f kW", value)
    }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        return f
    }()

    static let dateTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy, HH:mm"
        return f
    }()

    static func date(_ d: Date) -> String { dateFormatter.string(from: d) }
    static func dateTime(_ d: Date) -> String { dateTimeFormatter.string(from: d) }
}
