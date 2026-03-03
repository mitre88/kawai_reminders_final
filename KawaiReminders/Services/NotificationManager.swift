//
//  NotificationManager.swift
//  KawaiReminders
//
//  Manages local notifications for reminders
//

import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var permissionGranted = false
    
    private init() {}
    
    // Request notification permissions
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            permissionGranted = granted
            return granted
        } catch {
            print("Error requesting notification permission: \(error)")
            return false
        }
    }
    
    // Check current notification permission status
    func checkPermissionStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        permissionGranted = settings.authorizationStatus == .authorized
    }
    
    // Schedule notification for a reminder
    func scheduleNotification(for reminder: Reminder) {
        guard let notificationTime = reminder.notificationTime,
              reminder.notificationEnabled,
              !reminder.isCompleted else { return }
        
        let content = UNMutableNotificationContent()
        content.title = LanguageManager.shared.localized("reminder_notification_title")
        content.body = reminder.title
        content.sound = .default
        content.badge = 1
        
        // Add reminder ID to userInfo for handling taps
        content.userInfo = ["reminderId": reminder.id.uuidString]
        
        // Create trigger based on notification time
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notificationTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: reminder.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        // Add to notification center
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    // Cancel notification for a reminder
    func cancelNotification(for reminder: Reminder) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
    }
    
    // Cancel all notifications
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // Reschedule notification (used when updating reminder)
    func rescheduleNotification(for reminder: Reminder) {
        cancelNotification(for: reminder)
        scheduleNotification(for: reminder)
    }
}
