//
//  DebugLaunch.swift
//  FlueFit
//
//  Launch-argument helpers used for UI testing / screenshots.
//  Reads ProcessInfo arguments; no effect in normal use (no args passed).
//

import Foundation

enum Launch {
    private static var args: [String] { ProcessInfo.processInfo.arguments }

    /// Initial tab index, e.g. `-startTab 1`.
    static var startTab: Int? { intValue(after: "-startTab") }

    /// Auto-push the first project into a stage editor, e.g. `-openStage draught`.
    static var openStage: String? { stringValue(after: "-openStage") }

    private static func stringValue(after flag: String) -> String? {
        guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
    private static func intValue(after flag: String) -> Int? {
        guard let s = stringValue(after: flag) else { return nil }
        return Int(s)
    }
}
