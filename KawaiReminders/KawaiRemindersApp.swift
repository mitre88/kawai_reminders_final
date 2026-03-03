//
//  KawaiRemindersApp.swift
//  KawaiReminders
//
//  Created with OpenClaw
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct KawaiRemindersApp: App {
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var showLaunchScreen = true

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Reminder.self,
            ChatMessage.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    init() {
        UNUserNotificationCenter.current().delegate = AppNotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .opacity(showLaunchScreen ? 0 : 1)

                if showLaunchScreen {
                    LaunchScreen()
                        .transition(.opacity.combined(with: .scale(scale: 1.05)))
                }
            }
            .task {
                try? await Task.sleep(nanoseconds: 2_200_000_000)
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showLaunchScreen = false
                }

                await notificationManager.checkPermissionStatus()
                if !notificationManager.permissionGranted {
                    _ = await notificationManager.requestPermission()
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}

// Notification Delegate
class AppNotificationDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    static let shared = AppNotificationDelegate()

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
