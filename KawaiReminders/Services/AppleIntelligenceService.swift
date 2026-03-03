//
//  AppleIntelligenceService.swift
//  KawaiReminders
//
//  Apple Intelligence integration for smart reminder features
//

import Foundation
import NaturalLanguage

@MainActor
class AppleIntelligenceService: ObservableObject {
    @Published var suggestions: [String] = []
    
    // Simulate Apple Intelligence API (iOS 26 Foundation Models)
    // In production, this would use actual Apple Intelligence APIs
    
    /// Process natural language input and extract reminder details
    func processNaturalLanguage(_ text: String) -> (title: String, priority: Int, suggestedIcon: String) {
        let tagger = NLTagger(tagSchemes: [.lexicalClass, .nameType])
        tagger.string = text
        
        // Analyze sentiment and urgency
        let priority = detectPriority(in: text)
        let icon = suggestIcon(for: text)
        
        // Clean up the text for title
        let title = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return (title, priority, icon)
    }
    
    /// Detect priority based on keywords and sentiment
    private func detectPriority(in text: String) -> Int {
        let lowercased = text.lowercased()
        
        // High priority keywords
        let highPriorityWords = ["urgent", "asap", "importante", "emergency", "urgente", "ahora"]
        if highPriorityWords.contains(where: { lowercased.contains($0) }) {
            return 2
        }
        
        // Medium priority keywords
        let mediumPriorityWords = ["soon", "pronto", "today", "hoy", "importante"]
        if mediumPriorityWords.contains(where: { lowercased.contains($0) }) {
            return 1
        }
        
        return 0
    }
    
    /// Suggest icon based on content analysis
    private func suggestIcon(for text: String) -> String {
        let lowercased = text.lowercased()
        
        if lowercased.contains("birthday") || lowercased.contains("cumpleaños") || lowercased.contains("cake") {
            return "birthday.cake.fill"
        } else if lowercased.contains("party") || lowercased.contains("fiesta") || lowercased.contains("celebrar") {
            return "party.popper.fill"
        } else if lowercased.contains("gift") || lowercased.contains("regalo") || lowercased.contains("present") {
            return "gift.fill"
        } else if lowercased.contains("love") || lowercased.contains("amor") || lowercased.contains("heart") {
            return "heart.fill"
        } else if lowercased.contains("important") || lowercased.contains("importante") {
            return "star.fill"
        }
        
        return "balloon.fill"
    }
    
    /// Generate smart suggestions based on context
    func generateSuggestions(for existingReminders: [Reminder]) async {
        // Simulate AI-generated suggestions
        // In production, this would use Apple's Foundation Models
        
        let templates = [
            "Comprar flores para mamá 💐",
            "Preparar pastel de cumpleaños 🎂",
            "Envolver regalos 🎁",
            "Decorar la casa 🎈",
            "Enviar invitaciones 💌",
            "Hacer lista de compras 📝"
        ]
        
        // Filter out suggestions similar to existing reminders
        let existingTitles = existingReminders.map { $0.title.lowercased() }
        let filtered = templates.filter { suggestion in
            !existingTitles.contains(where: { suggestion.lowercased().contains($0) })
        }
        
        suggestions = Array(filtered.prefix(3))
    }
    
    /// Context-aware prioritization
    func reprioritizeReminders(_ reminders: [Reminder]) -> [Reminder] {
        // Sort by priority (high to low), then by creation date (newest first)
        return reminders.sorted { reminder1, reminder2 in
            if reminder1.priority != reminder2.priority {
                return reminder1.priority > reminder2.priority
            }
            return reminder1.createdAt > reminder2.createdAt
        }
    }
}
