//
//  AddReminderView.swift
//  KawaiReminders
//
//  Refined view for adding new reminders with kawaii aesthetic and AI assistance
//

import SwiftUI
import UIKit

struct AddReminderView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var aiService = AppleIntelligenceService()

    @State private var reminderText: String = ""
    @State private var selectedIcon: String = "balloon.fill"
    @State private var selectedColor: String = "pink"
    @State private var showIconPicker = false
    @State private var dueDate: Date?
    @State private var notificationTime: Date?
    @State private var showDueDatePicker = false
    @State private var showNotificationTimePicker = false
    @State private var appeared = false
    @State private var languageManager = LanguageManager.shared

    let onAdd: (String, String, String, Int, Date?, Date?) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(red: 0.97, green: 0.95, blue: 0.99)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // AI Suggestions
                        if !aiService.suggestions.isEmpty {
                            suggestionsSection
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 10)
                                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.05), value: appeared)
                        }

                        // Icon and color picker
                        iconColorSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1), value: appeared)

                        // Icon grid
                        if showIconPicker {
                            iconGridSection
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.95, anchor: .top).combined(with: .opacity),
                                    removal: .scale(scale: 0.95, anchor: .top).combined(with: .opacity)
                                ))
                        }

                        // Text input
                        textInputSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15), value: appeared)

                        // Date & Notification
                        dateNotificationSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.2), value: appeared)

                        // Add button
                        addButton
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.25), value: appeared)
                    }
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle(languageManager.localized("add_reminder_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageManager.localized("cancel_button")) {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .medium, design: .default))
                }
            }
        }
        .task {
            await aiService.generateSuggestions(for: [])
        }
        .onAppear {
            appeared = true
        }
    }

    // MARK: - Sections

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(red: 0.7, green: 0.4, blue: 0.95))
                Text(languageManager.localized("ai_suggestions_title"))
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .foregroundStyle(Color(red: 0.35, green: 0.25, blue: 0.45))
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(aiService.suggestions, id: \.self) { suggestion in
                        Button(action: { reminderText = suggestion }) {
                            Text(suggestion)
                                .font(.system(size: 14, weight: .medium, design: .default))
                                .foregroundStyle(Color(red: 0.5, green: 0.25, blue: 0.7))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(.white)
                                        .shadow(color: Color(red: 0.7, green: 0.4, blue: 0.95).opacity(0.12), radius: 8, y: 3)
                                )
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var iconColorSection: some View {
        HStack(spacing: 16) {
            // Icon preview
            Button(action: {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    showIconPicker.toggle()
                }
            }) {
                KawaiiCategoryIcon(iconName: selectedIcon, colorName: selectedColor, size: 56)
            }

            // Color picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(IconColorOption.allCases, id: \.self) { colorOption in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedColor = colorOption.rawValue
                            }
                        }) {
                            ZStack {
                                Circle()
                                    .fill(colorFor(colorOption.rawValue))
                                    .frame(width: 38, height: 38)
                                    .shadow(color: colorFor(colorOption.rawValue).opacity(0.4), radius: selectedColor == colorOption.rawValue ? 6 : 0, y: 2)

                                if selectedColor == colorOption.rawValue {
                                    Circle()
                                        .stroke(.white, lineWidth: 3)
                                        .frame(width: 38, height: 38)
                                    Circle()
                                        .stroke(colorFor(colorOption.rawValue).opacity(0.3), lineWidth: 1)
                                        .frame(width: 44, height: 44)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var iconGridSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageManager.localized("choose_icon"))
                .font(.system(size: 13, weight: .semibold, design: .default))
                .foregroundStyle(Color(red: 0.35, green: 0.25, blue: 0.45))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 14) {
                ForEach(ReminderIcon.allCases, id: \.self) { icon in
                    Button(action: {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        selectedIcon = icon.rawValue
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showIconPicker = false
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(selectedIcon == icon.rawValue
                                    ? AnyShapeStyle(colorGradient)
                                    : AnyShapeStyle(Color(red: 0.94, green: 0.92, blue: 0.97)))
                                .frame(width: 52, height: 52)

                            Image(systemName: icon.rawValue)
                                .font(.system(size: 22))
                                .foregroundStyle(selectedIcon == icon.rawValue ? .white : Color(red: 0.45, green: 0.35, blue: 0.55))
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white)
                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
        )
        .padding(.horizontal, 20)
    }

    private var textInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(languageManager.localized("add_reminder_placeholder"))
                .font(.system(size: 13, weight: .semibold, design: .default))
                .foregroundStyle(Color(red: 0.35, green: 0.25, blue: 0.45))

            TextField(languageManager.localized("reminder_text_placeholder"), text: $reminderText, axis: .vertical)
                .font(.system(size: 16, design: .default))
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white)
                        .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
                )
                .lineLimit(3...6)
        }
        .padding(.horizontal, 20)
    }

    private var dateNotificationSection: some View {
        VStack(spacing: 12) {
            // Due date
            VStack(spacing: 8) {
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        showDueDatePicker.toggle()
                    }
                }) {
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(red: 0.7, green: 0.4, blue: 0.95).opacity(0.1))
                                .frame(width: 32, height: 32)
                            Image(systemName: "calendar")
                                .font(.system(size: 15))
                                .foregroundStyle(Color(red: 0.7, green: 0.4, blue: 0.95))
                        }
                        if let date = dueDate {
                            Text(date, style: .date)
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                        } else {
                            Text(languageManager.localized("set_due_date"))
                                .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                        }
                        Spacer()
                        if dueDate != nil {
                            Button(action: { dueDate = nil }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6).opacity(0.4))
                            }
                        }
                    }
                    .font(.system(size: 16, design: .default))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.white)
                            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
                    )
                }
                .buttonStyle(.plain)

                if showDueDatePicker {
                    DatePicker("", selection: Binding(
                        get: { dueDate ?? Date() },
                        set: { dueDate = $0 }
                    ), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(Color(red: 0.89, green: 0.0, blue: 0.49))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.white)
                            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
                    )
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95, anchor: .top).combined(with: .opacity),
                        removal: .scale(scale: 0.95, anchor: .top).combined(with: .opacity)
                    ))
                }
            }

            // Notification
            VStack(spacing: 8) {
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        showNotificationTimePicker.toggle()
                    }
                }) {
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.1))
                                .frame(width: 32, height: 32)
                            Image(systemName: "bell.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(Color(red: 0.89, green: 0.0, blue: 0.49))
                        }
                        if let time = notificationTime {
                            Text("\(time, style: .date) \(time, style: .time)")
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                        } else {
                            Text(languageManager.localized("set_notification"))
                                .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                        }
                        Spacer()
                        if notificationTime != nil {
                            Button(action: { notificationTime = nil }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6).opacity(0.4))
                            }
                        }
                    }
                    .font(.system(size: 16, design: .default))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.white)
                            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
                    )
                }
                .buttonStyle(.plain)

                if showNotificationTimePicker {
                    DatePicker("", selection: Binding(
                        get: { notificationTime ?? Date() },
                        set: { notificationTime = $0 }
                    ), displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
                    .tint(Color(red: 0.89, green: 0.0, blue: 0.49))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.white)
                            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
                    )
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95, anchor: .top).combined(with: .opacity),
                        removal: .scale(scale: 0.95, anchor: .top).combined(with: .opacity)
                    ))
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var addButton: some View {
        Button(action: addReminder) {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
                Text(languageManager.localized("add_reminder_button"))
                    .font(.system(size: 17, weight: .bold, design: .default))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.65, green: 0.0, blue: 0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.3), radius: 16, y: 6)
            )
        }
        .disabled(reminderText.isEmpty)
        .opacity(reminderText.isEmpty ? 0.45 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: reminderText.isEmpty)
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    // MARK: - Actions

    private func addReminder() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        let processed = aiService.processNaturalLanguage(reminderText)
        onAdd(processed.title, selectedIcon, selectedColor, processed.priority, dueDate, notificationTime)
        dismiss()
    }

    // MARK: - Helpers

    private var colorGradient: LinearGradient {
        getColorGradient(for: selectedColor)
    }

    private func getColorGradient(for color: String) -> LinearGradient {
        LinearGradient(
            colors: [colorFor(color), colorFor(color).opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func colorFor(_ name: String) -> Color {
        switch name {
        case "pink": return Color(red: 0.89, green: 0.0, blue: 0.49)
        case "purple": return Color(red: 0.7, green: 0.4, blue: 0.95)
        case "blue": return Color(red: 0.35, green: 0.55, blue: 0.95)
        case "mint": return Color(red: 0.3, green: 0.85, blue: 0.75)
        case "yellow": return Color(red: 1, green: 0.82, blue: 0.25)
        case "orange": return Color(red: 1, green: 0.6, blue: 0.3)
        default: return Color(red: 0.89, green: 0.0, blue: 0.49)
        }
    }
}
