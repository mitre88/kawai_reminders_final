//
//  FoundationModelService.swift
//  KawaiReminders
//
//  On-device AI chat using Apple Foundation Models (iOS 26)
//  3B parameter model, 100% on-device, no internet required
//

import Foundation
import FoundationModels

@MainActor @Observable
final class FoundationModelService {

    private var session: LanguageModelSession?
    var isAvailable = false
    var isGenerating = false
    var streamedText = ""

    // MARK: - Availability

    func checkAvailability() {
        let status = SystemLanguageModel.default.availability
        isAvailable = (status == .available)
    }

    // MARK: - Session Management

    func createSession(with reminders: [Reminder]) {
        let lang = LanguageManager.shared.currentLanguage

        let reminderContext = reminders.prefix(20).map { reminder in
            let status: String
            let priorityLabel: String
            let dueLabel: String

            switch lang {
            case "fr":
                status = reminder.isCompleted ? "terminé" : "en attente"
                priorityLabel = switch reminder.priority {
                case 2: "haute"
                case 1: "moyenne"
                default: "normale"
                }
                dueLabel = reminder.dueDate.map { " (échéance: \(formatDate($0)))" } ?? ""
            case "en":
                status = reminder.isCompleted ? "completed" : "pending"
                priorityLabel = switch reminder.priority {
                case 2: "high"
                case 1: "medium"
                default: "normal"
                }
                dueLabel = reminder.dueDate.map { " (due: \(formatDate($0)))" } ?? ""
            default:
                status = reminder.isCompleted ? "completado" : "pendiente"
                priorityLabel = switch reminder.priority {
                case 2: "alta"
                case 1: "media"
                default: "normal"
                }
                dueLabel = reminder.dueDate.map { " (vence: \(formatDate($0)))" } ?? ""
            }

            return "- \(reminder.title) [\(status), \(priorityLabel)\(dueLabel)]"
        }.joined(separator: "\n")

        let instructions: String
        switch lang {
        case "fr":
            instructions = """
            Tu es une assistante kawaii et adorable qui aide avec les rappels et les tâches. \
            Ton nom est Sakura. Tu réponds toujours de manière douce, motivante et avec une personnalité kawaii. \
            Tu utilises occasionnellement des expressions comme "uwu", "nyan~" sans exagérer. \
            Tu peux donner des conseils sur la productivité et l'organisation. \
            Tu encourages toujours l'utilisateur à terminer ses tâches. \
            Tu réponds en français. \
            Tu gardes tes réponses concises (2-3 phrases maximum). \
            \
            Contexte actuel des rappels de l'utilisateur: \
            \(reminderContext.isEmpty ? "Pas encore de rappels." : reminderContext)
            """
        case "en":
            instructions = """
            You are a kawaii and adorable assistant who helps with reminders and pending tasks. \
            Your name is Sakura. You always respond in a sweet, motivating way with a kawaii personality. \
            You occasionally use expressions like "uwu", "nyan~" but without overdoing it. \
            You can give advice on productivity and organization. \
            You always encourage the user to complete their tasks. \
            You respond in English. \
            Keep your responses concise (2-3 sentences max). \
            \
            Current user reminders context: \
            \(reminderContext.isEmpty ? "No reminders yet." : reminderContext)
            """
        default:
            instructions = """
            Eres una asistente kawaii y adorable que ayuda con recordatorios y tareas pendientes. \
            Tu nombre es Sakura. Respondes siempre de forma dulce, motivadora y con personalidad kawaii. \
            Usas ocasionalmente expresiones como "uwu", "nyan~" pero sin exagerar. \
            Puedes dar consejos sobre productividad y organización. \
            Siempre animas al usuario a completar sus tareas. \
            Respondes en español. \
            Mantienes tus respuestas concisas (2-3 oraciones máximo). \
            \
            Contexto actual de recordatorios del usuario: \
            \(reminderContext.isEmpty ? "No tiene recordatorios aún." : reminderContext)
            """
        }

        session = LanguageModelSession(instructions: instructions)
    }

    // MARK: - Chat

    func sendMessage(_ text: String) async throws -> String {
        guard let session else {
            throw FoundationModelError.sessionNotReady
        }

        isGenerating = true
        streamedText = ""

        defer { isGenerating = false }

        let response = try await session.respond(to: text)
        streamedText = response.content
        return response.content
    }

    func streamMessage(_ text: String) async throws -> String {
        guard let session else {
            throw FoundationModelError.sessionNotReady
        }

        isGenerating = true
        streamedText = ""

        defer { isGenerating = false }

        var fullText = ""
        for try await partial in session.streamResponse(to: text) {
            fullText = partial.content
            streamedText = fullText
        }

        return fullText
    }

    // MARK: - Prewarm

    func prewarm() async {
        guard session != nil else { return }
        do {
            try await session?.prewarm()
        } catch {
            // Prewarm is best-effort
        }
    }

    // MARK: - Helpers

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

enum FoundationModelError: LocalizedError {
    case sessionNotReady
    case notAvailable

    var errorDescription: String? {
        switch self {
        case .sessionNotReady: return "AI session not ready"
        case .notAvailable: return "Apple Intelligence not available on this device"
        }
    }
}
