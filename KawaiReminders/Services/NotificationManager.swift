//
//  NotificationManager.swift
//  KawaiReminders
//
//  Manages local notifications for reminders.
//  Notification scheduling uses background-safe completion handlers.
//

import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var permissionGranted = false

    private init() {}

    // MARK: - Permissions

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            permissionGranted = granted
            return granted
        } catch {
            print("[NotificationManager] Error requesting permission: \(error)")
            return false
        }
    }

    func checkPermissionStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        permissionGranted = settings.authorizationStatus == .authorized
    }

    // MARK: - Scheduling

    func scheduleNotification(for reminder: Reminder) {
        guard let notificationTime = reminder.notificationTime,
              reminder.notificationEnabled,
              !reminder.isCompleted else { return }

        let content = UNMutableNotificationContent()
        content.title = LanguageManager.shared.localized("reminder_notification_title")
        content.body = reminder.title
        content.sound = .default
        content.badge = 1
        content.userInfo = ["reminderId": reminder.id.uuidString]

        // Ensure notification time is in the future
        guard notificationTime > Date() else { return }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: notificationTime
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: reminder.id.uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[NotificationManager] Error scheduling notification: \(error)")
            }
        }
    }

    func cancelNotification(for reminder: Reminder) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func rescheduleNotification(for reminder: Reminder) {
        cancelNotification(for: reminder)
        scheduleNotification(for: reminder)
    }
}
