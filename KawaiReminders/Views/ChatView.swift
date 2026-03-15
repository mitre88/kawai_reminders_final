//
//  ChatView.swift
//  KawaiReminders
//
//  On-device AI chat using Apple Foundation Models (iOS 26).
//  Chat history persisted via SwiftData. Full VoiceOver support.
//

import SwiftUI
import SwiftData

struct ChatView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChatMessage.createdAt) private var messages: [ChatMessage]
    @Query private var reminders: [Reminder]
    @AppStorage("selected_theme") private var selectedThemeID = AppTheme.kawaii.rawValue

    @State private var foundationService = FoundationModelService()
    @State private var inputText = ""
    @State private var showWelcome = true
    @State private var languageManager = LanguageManager.shared
    @FocusState private var isInputFocused: Bool

    private var currentTheme: AppTheme {
        AppTheme(rawValue: selectedThemeID) ?? .kawaii
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: currentTheme.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                chatHeader

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if messages.isEmpty && showWelcome {
                                welcomeView
                                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                            }

                            ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
                                MessageBubble(message: message, isLatest: index == messages.count - 1)
                                    .transition(.asymmetric(
                                        insertion: .scale(scale: 0.8).combined(with: .opacity).combined(with: .offset(y: 20)),
                                        removal: .opacity
                                    ))
                            }

                            if foundationService.isGenerating {
                                TypingIndicator()
                                    .transition(.scale(scale: 0.8).combined(with: .opacity))
                                    .accessibilityLabel("Sakura is typing")
                            }

                            Color.clear
                                .frame(height: 1)
                                .id("bottom")
                        }
                        .padding(.vertical, 16)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: messages.count) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: foundationService.isGenerating) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                }

                inputBar
            }
        }
        .ignoresSafeArea(edges: .top)
        .task {
            foundationService.checkAvailability()
            foundationService.createSession(with: Array(reminders))
            await foundationService.prewarm()
        }
    }

    // MARK: - Chat Header

    private var chatHeader: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [currentTheme.accentColor, currentTheme.supportingAccentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                    .shadow(color: currentTheme.accentColor.opacity(0.25), radius: 6, y: 2)

                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Sakura")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                HStack(spacing: 4) {
                    Circle()
                        .fill(foundationService.isAvailable ? Color.green : Color.orange)
                        .frame(width: 6, height: 6)
                        .accessibilityHidden(true)

                    Text(foundationService.isAvailable
                         ? languageManager.localized("chat_ai_status_available")
                         : languageManager.localized("chat_ai_status_unavailable"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Sakura AI, \(foundationService.isAvailable ? languageManager.localized("chat_ai_status_available") : languageManager.localized("chat_ai_status_unavailable"))")

            Spacer()

            if !messages.isEmpty {
                Button(action: clearChat) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08)))
                }
                .accessibilityLabel(languageManager.localized("chat_clear"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            .white.opacity(0.85)
                .shadow(.drop(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 8, y: 4))
        )
    }

    // MARK: - Welcome View

    private var welcomeView: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 40)

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1, green: 0.8, blue: 0.9).opacity(0.5), Color(red: 0.9, green: 0.7, blue: 1).opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .blur(radius: 12)

                KawaiiFace(size: 80, backgroundColor: Color(red: 1, green: 0.75, blue: 0.85), secondaryColor: Color(red: 0.85, green: 0.6, blue: 0.95))

                Image(systemName: "sparkles")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(red: 0.85, green: 0.6, blue: 0.1))
                    .offset(x: 35, y: -30)
            }
            .accessibilityHidden(true)

            Text(languageManager.localized("chat_welcome_title"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

            Text(languageManager.localized("chat_welcome_message"))
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            VStack(spacing: 10) {
                quickAction(languageManager.localized("chat_quick_action_1"), icon: "checklist")
                quickAction(languageManager.localized("chat_quick_action_2"), icon: "lightbulb.fill")
                quickAction(languageManager.localized("chat_quick_action_3"), icon: "calendar.badge.clock")
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 24)
    }

    private func quickAction(_ text: String, icon: String) -> some View {
        Button(action: {
            inputText = text
            sendMessage()
        }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(red: 0.7, green: 0.4, blue: 0.95).opacity(0.1))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color(red: 0.7, green: 0.4, blue: 0.95))
                }
                .accessibilityHidden(true)

                Text(text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer()

                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Color(red: 0.7, green: 0.4, blue: 0.95).opacity(0.3))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.white.opacity(0.95))
                    .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 3)
            )
        }
        .accessibilityLabel(text)
        .accessibilityHint("Send this message to Sakura")
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                TextField(languageManager.localized("chat_placeholder"), text: $inputText, axis: .vertical)
                    .font(.system(size: 17))
                    .lineLimit(1...4)
                    .focused($isInputFocused)
                    .onSubmit { sendMessage() }
                    .accessibilityLabel(languageManager.localized("chat_placeholder"))

                if !inputText.isEmpty {
                    Button(action: { inputText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.gray.opacity(0.4))
                    }
                    .accessibilityLabel("Clear text")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.white)
                    .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08), radius: 10, y: 3)
            )

            Button(action: sendMessage) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: inputText.trimmingCharacters(in: .whitespaces).isEmpty || foundationService.isGenerating
                                    ? [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]
                                    : [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.0, blue: 0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .shadow(color: inputText.isEmpty ? .clear : .pink.opacity(0.3), radius: 6, y: 2)

                    Image(systemName: "arrow.up")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || foundationService.isGenerating)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: inputText.isEmpty)
            .accessibilityLabel("Send message")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            .white.opacity(0.85)
                .shadow(.drop(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 8, y: -4))
        )
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !foundationService.isGenerating else { return }

        inputText = ""
        showWelcome = false

        let userMessage = ChatMessage(content: text, isFromUser: true)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            modelContext.insert(userMessage)
        }

        Task {
            do {
                let response = try await foundationService.streamMessage(text)
                let aiMessage = ChatMessage(content: response, isFromUser: false)
                await MainActor.run {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        modelContext.insert(aiMessage)
                    }
                }
            } catch {
                let errorMessage = ChatMessage(content: languageManager.localized("chat_error_message"), isFromUser: false)
                await MainActor.run {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        modelContext.insert(errorMessage)
                    }
                }
            }
        }
    }

    private func clearChat() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            for message in messages {
                modelContext.delete(message)
            }
            showWelcome = true
        }
        foundationService.createSession(with: Array(reminders))
    }
}
