//
//  NotificationManager.swift
//  FlueFit
//
//  Real UNUserNotificationCenter scheduling for maintenance reminders:
//  chimney sweep, CO-alarm check, cowl/liner inspection.
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization(_ completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async { completion?(granted) }
        }
    }

    func schedule(_ reminder: ReminderItem) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized ||
                  settings.authorizationStatus == .provisional ||
                  settings.authorizationStatus == .notDetermined else { return }

            let content = UNMutableNotificationContent()
            content.title = reminder.type.rawValue
            content.body = reminder.stoveTitle.isEmpty
                ? self.body(for: reminder.type)
                : "\(reminder.stoveTitle): \(self.body(for: reminder.type))"
            content.sound = .default

            let trigger: UNNotificationTrigger
            if let interval = reminder.repeatInterval.seconds {
                trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: max(60, interval), repeats: true)
            } else {
                let secs = max(5, reminder.fireDate.timeIntervalSinceNow)
                trigger = UNTimeIntervalNotificationTrigger(timeInterval: secs, repeats: false)
            }

            let request = UNNotificationRequest(identifier: reminder.notifID,
                                                content: content, trigger: trigger)
            center.add(request, withCompletionHandler: nil)
        }
    }

    func cancel(_ reminder: ReminderItem) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [reminder.notifID])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private func body(for type: ReminderType) -> String {
        switch type {
        case .sweep: return "Time to sweep the chimney for safe, clean draught."
        case .coAlarm: return "Test the CO alarm and replace the battery if needed."
        case .cowl: return "Inspect the cowl and liner for blockage, nests or damage."
        case .general: return "Scheduled stove safety check."
        }
    }
}
