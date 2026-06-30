//
//  MotionManager.swift
//  FlueFit
//
//  Lightweight CoreMotion wrapper for gyroscope parallax in onboarding.
//

import SwiftUI
import CoreMotion

final class MotionManager: ObservableObject {
    @Published var roll: Double = 0
    @Published var pitch: Double = 0
    private let manager = CMMotionManager()

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1 / 30
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let m = motion else { return }
            self?.roll = m.attitude.roll
            self?.pitch = m.attitude.pitch
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        roll = 0
        pitch = 0
    }
}
