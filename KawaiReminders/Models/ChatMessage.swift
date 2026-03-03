//
//  ChatMessage.swift
//  KawaiReminders
//
//  SwiftData model for on-device chat messages with AI assistant
//

import Foundation
import SwiftData

@Model
final class ChatMessage {
    var id: UUID
    var content: String
    var isFromUser: Bool
    var createdAt: Date

    init(content: String, isFromUser: Bool) {
        self.id = UUID()
        self.content = content
        self.isFromUser = isFromUser
        self.createdAt = Date()
    }
}
