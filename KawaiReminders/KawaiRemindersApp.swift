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
    @State private var showLaunchScreen = !ProcessInfo.processInfo.arguments.contains(AppLaunchArgument.skipLaunchScreen)

    var sharedModelContainer: ModelContainer = {
        let launchArguments = ProcessInfo.processInfo.arguments
        let schema = Schema([
            Reminder.self,
            ChatMessage.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: launchArguments.contains(AppLaunchArgument.uiTestMode)
        )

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
                if showLaunchScreen {
                    try? await Task.sleep(nanoseconds: 2_200_000_000)
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        showLaunchScreen = false
                    }
                }

                if ProcessInfo.processInfo.arguments.contains(AppLaunchArgument.seedDemoData) {
                    seedDemoDataIfNeeded()
                }

                await notificationManager.checkPermissionStatus()
            }
        }
        .modelContainer(sharedModelContainer)
    }

    @MainActor
    private func seedDemoDataIfNeeded() {
        let context = sharedModelContainer.mainContext

        let existingReminders = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
        if existingReminders.isEmpty {
            let calendar = Calendar.current
            let now = Date()

            let birthday = Reminder(
                title: "Buy birthday candles",
                iconName: "birthday.cake.fill",
                iconColor: "pink",
                priority: 2,
                dueDate: now,
                notificationTime: calendar.date(byAdding: .hour, value: 2, to: now)
            )
            birthday.createdAt = calendar.date(byAdding: .hour, value: -6, to: now) ?? now

            let flowers = Reminder(
                title: "Order flowers for mom",
                iconName: "gift.fill",
                iconColor: "purple",
                priority: 1,
                dueDate: calendar.date(byAdding: .day, value: 1, to: now),
                notificationTime: calendar.date(byAdding: .hour, value: 5, to: now)
            )
            flowers.createdAt = calendar.date(byAdding: .hour, value: -4, to: now) ?? now

            let invitations = Reminder(
                title: "Send party invitations",
                iconName: "party.popper.fill",
                iconColor: "blue",
                priority: 1,
                dueDate: calendar.date(byAdding: .day, value: 2, to: now),
                notificationTime: nil
            )
            invitations.createdAt = calendar.date(byAdding: .hour, value: -2, to: now) ?? now

            let wrappedGift = Reminder(
                title: "Wrap the gift box",
                iconName: "gift.fill",
                iconColor: "mint",
                priority: 0,
                dueDate: calendar.date(byAdding: .day, value: -1, to: now),
                notificationTime: nil
            )
            wrappedGift.isCompleted = true
            wrappedGift.completedAt = calendar.date(byAdding: .minute, value: -40, to: now)

            [birthday, flowers, invitations, wrappedGift].forEach(context.insert)
        }

        let existingMessages = (try? context.fetch(FetchDescriptor<ChatMessage>())) ?? []
        if existingMessages.isEmpty {
            let user = ChatMessage(content: "What should I finish first today?", isFromUser: true)
            let assistant = ChatMessage(content: "Start with the birthday candles, then order the flowers. That clears your urgent tasks first, nyan~", isFromUser: false)
            context.insert(user)
            context.insert(assistant)
        }

        try? context.save()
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
