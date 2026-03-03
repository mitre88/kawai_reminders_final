//
//  Reminder.swift
//  KawaiReminders
//
//  Data model for reminders
//

import Foundation
import SwiftData

@Model
final class Reminder {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var iconName: String
    var iconColor: String
    var createdAt: Date
    var completedAt: Date?
    var priority: Int // 0 = normal, 1 = medium, 2 = high (AI-assigned)
    var dueDate: Date?
    var notificationTime: Date?
    var notificationEnabled: Bool
    
    init(title: String, iconName: String = "gift", iconColor: String = "pink", priority: Int = 0, dueDate: Date? = nil, notificationTime: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.iconName = iconName
        self.iconColor = iconColor
        self.createdAt = Date()
        self.completedAt = nil
        self.priority = priority
        self.dueDate = dueDate
        self.notificationTime = notificationTime
        self.notificationEnabled = notificationTime != nil
    }
}

// Icon options for reminders
enum ReminderIcon: String, CaseIterable {
    case gift = "gift.fill"
    case cake = "birthday.cake.fill"
    case balloon = "balloon.fill"
    case party = "party.popper.fill"
    case heart = "heart.fill"
    case star = "star.fill"
    case sparkles = "sparkles"
    case moon = "moon.stars.fill"
    case cloud = "cloud.fill"
    case sun = "sun.max.fill"
    
    var displayName: String {
        rawValue.replacingOccurrences(of: ".fill", with: "")
    }
}

// Color options for icons
enum IconColorOption: String, CaseIterable {
    case pink = "pink"
    case purple = "purple"
    case blue = "blue"
    case mint = "mint"
    case yellow = "yellow"
    case orange = "orange"
    
    var color: String {
        rawValue
    }
}
