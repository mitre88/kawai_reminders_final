//
//  ContentView.swift
//  KawaiReminders
//
//  Main view with kawaii aesthetic, functional tabs, and fluid transitions
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var reminders: [Reminder]

    @StateObject private var aiService = AppleIntelligenceService()
    @StateObject private var notificationManager = NotificationManager.shared

    @State private var showAddReminder = false
    @State private var pendingExpanded = true
    @State private var completedExpanded = true
    @State private var selectedTab = 0
    @State private var appeared = false
    @State private var showLanguagePicker = false
    @State private var languageManager = LanguageManager.shared

    @Namespace private var tabAnimation

    var pendingReminders: [Reminder] {
        aiService.reprioritizeReminders(reminders.filter { !$0.isCompleted })
    }

    var completedReminders: [Reminder] {
        reminders.filter { $0.isCompleted }.sorted { $0.completedAt ?? Date() > $1.completedAt ?? Date() }
    }

    var body: some View {
        ZStack {
            // Background
            backgroundGradient
                .ignoresSafeArea()

            // Floating particles
            FloatingParticles(count: 10)
                .ignoresSafeArea()

            // Tab content
            VStack(spacing: 0) {
                switch selectedTab {
                case 0:
                    homeTab
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: -30)),
                            removal: .opacity.combined(with: .offset(x: -30))
                        ))
                case 1:
                    calendarTab
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: selectedTab > 0 ? 30 : -30)),
                            removal: .opacity.combined(with: .offset(x: -30))
                        ))
                case 2:
                    ChatView()
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: 30)),
                            removal: .opacity.combined(with: .offset(x: 30))
                        ))
                default:
                    settingsTab
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: 30)),
                            removal: .opacity.combined(with: .offset(x: 30))
                        ))
                }

                Spacer(minLength: 0)
            }

            // FAB (only on home tab)
            if selectedTab == 0 {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        fabButton
                            .padding(.trailing, 24)
                            .padding(.bottom, 100)
                    }
                }
                .transition(.scale(scale: 0.5).combined(with: .opacity))
            }

            // Tab bar
            VStack {
                Spacer()
                tabBar
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: selectedTab)
        .sheet(isPresented: $showAddReminder) {
            AddReminderView { title, icon, color, priority, dueDate, notificationTime in
                addReminder(title: title, icon: icon, color: color, priority: priority, dueDate: dueDate, notificationTime: notificationTime)
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerSheet(languageManager: languageManager)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.82, blue: 0.9),
                Color(red: 0.92, green: 0.72, blue: 1.0),
                Color(red: 0.88, green: 0.78, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Home Tab

    private var homeTab: some View {
        VStack(spacing: 0) {
            KawaiiHeader()
                .padding(.bottom, 16)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : -20)

            ScrollView {
                VStack(spacing: 20) {
                    // Pending section
                    if !pendingReminders.isEmpty {
                        CollapsibleSection(
                            title: languageManager.localized("section_pending"),
                            count: pendingReminders.count,
                            isExpanded: $pendingExpanded
                        ) {
                            ForEach(Array(pendingReminders.enumerated()), id: \.element.id) { index, reminder in
                                ReminderCard(
                                    reminder: reminder,
                                    onToggleComplete: { toggleReminder(reminder) },
                                    onDelete: { deleteReminder(reminder) }
                                )
                                .padding(.horizontal, 20)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.85).combined(with: .opacity).combined(with: .offset(y: 10)),
                                    removal: .scale(scale: 0.85).combined(with: .opacity)
                                ))
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 15)
                                .animation(
                                    .spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.06),
                                    value: appeared
                                )
                            }
                        }
                    }

                    // Completed section
                    if !completedReminders.isEmpty {
                        CollapsibleSection(
                            title: languageManager.localized("section_completed"),
                            count: completedReminders.count,
                            isExpanded: $completedExpanded
                        ) {
                            ForEach(completedReminders) { reminder in
                                ReminderCard(
                                    reminder: reminder,
                                    onToggleComplete: { toggleReminder(reminder) },
                                    onDelete: { deleteReminder(reminder) }
                                )
                                .padding(.horizontal, 20)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.85).combined(with: .opacity),
                                    removal: .scale(scale: 0.85).combined(with: .opacity)
                                ))
                            }
                        }
                    }

                    // Empty state
                    if reminders.isEmpty {
                        emptyState
                            .transition(.scale(scale: 0.9).combined(with: .opacity))
                    }
                }
                .padding(.bottom, 120)
            }
        }
    }

    // MARK: - Calendar Tab

    private var calendarTab: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 6) {
                Text(languageManager.localized("today"))
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                Text(formattedDate)
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08)))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)

            ScrollView {
                VStack(spacing: 16) {
                    // Today's reminders
                    let todayReminders = remindersForToday
                    if todayReminders.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar.badge.checkmark")
                                .font(.system(size: 40))
                                .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55).opacity(0.6))
                            Text(languageManager.localized("calendar_nothing_today"))
                                .font(.system(size: 16, weight: .medium, design: .default))
                                .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55).opacity(0.7))
                        }
                        .padding(.top, 60)
                    } else {
                        ForEach(Array(todayReminders.enumerated()), id: \.element.id) { index, reminder in
                            ReminderCard(
                                reminder: reminder,
                                onToggleComplete: { toggleReminder(reminder) },
                                onDelete: { deleteReminder(reminder) }
                            )
                            .padding(.horizontal, 20)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.85).combined(with: .opacity),
                                removal: .scale(scale: 0.85).combined(with: .opacity)
                            ))
                        }
                    }

                    // Upcoming section
                    let upcoming = upcomingReminders
                    if !upcoming.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(languageManager.localized("calendar_upcoming"))
                                .font(.system(size: 18, weight: .bold, design: .default))
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 20)
                                .padding(.top, 8)

                            ForEach(upcoming) { reminder in
                                ReminderCard(
                                    reminder: reminder,
                                    onToggleComplete: { toggleReminder(reminder) },
                                    onDelete: { deleteReminder(reminder) }
                                )
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                .padding(.bottom, 120)
            }
        }
    }

    // MARK: - Settings Tab

    private var settingsTab: some View {
        VStack(spacing: 0) {
            Text(languageManager.localized("settings_title"))
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)

            ScrollView {
                VStack(spacing: 16) {
                    settingsRow(icon: "bell.badge.fill", color: .pink, title: languageManager.localized("settings_notifications"), subtitle: notificationManager.permissionGranted ? languageManager.localized("settings_notifications_on") : languageManager.localized("settings_notifications_off"))

                    settingsRow(icon: "brain.head.profile.fill", color: .purple, title: languageManager.localized("settings_ai"), subtitle: languageManager.localized("settings_ai_subtitle"))

                    settingsRow(icon: "paintpalette.fill", color: .mint, title: languageManager.localized("settings_theme"), subtitle: languageManager.localized("settings_theme_value"))

                    // Language selector
                    Button(action: { showLanguagePicker = true }) {
                        settingsRow(icon: "globe", color: .blue, title: languageManager.localized("settings_language"), subtitle: languageManager.displayName)
                    }
                    .buttonStyle(.plain)

                    // Stats
                    VStack(spacing: 12) {
                        Text(languageManager.localized("stats_title"))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                            .frame(maxWidth: .infinity)

                        HStack(spacing: 16) {
                            statCard(value: "\(pendingReminders.count)", label: languageManager.localized("stats_pending"), color: .pink)
                            statCard(value: "\(completedReminders.count)", label: languageManager.localized("stats_completed"), color: .mint)
                            statCard(value: "\(reminders.count)", label: languageManager.localized("stats_total"), color: .purple)
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.white.opacity(0.92))
                            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08), radius: 12, y: 4)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
                .padding(.bottom, 120)
            }
        }
    }

    private func settingsRow(icon: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.opacity(0.1))
                    .frame(width: 42, height: 42)

                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .default))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                Text(subtitle)
                    .font(.system(size: 13, weight: .regular, design: .default))
                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(red: 0.7, green: 0.6, blue: 0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.95))
                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
        )
        .padding(.horizontal, 20)
    }

    private func statCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(color)

            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundStyle(Color(red: 0.4, green: 0.3, blue: 0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(color.opacity(0.06))
        )
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.08))
                    .frame(width: 110, height: 110)
                    .blur(radius: 12)

                KawaiiFace(
                    size: 80,
                    backgroundColor: Color(red: 1, green: 0.8, blue: 0.9),
                    secondaryColor: Color(red: 0.9, green: 0.7, blue: 1.0)
                )
            }

            Text(languageManager.localized("empty_state_title"))
                .font(.system(size: 22, weight: .bold, design: .default))
                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

            Text(languageManager.localized("empty_state_message"))
                .font(.system(size: 15, weight: .medium, design: .default))
                .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
    }

    // MARK: - FAB

    private var fabButton: some View {
        Button(action: { showAddReminder = true }) {
            ZStack {
                // Glow
                Circle()
                    .fill(Color.pink.opacity(0.3))
                    .frame(width: 72, height: 72)
                    .blur(radius: 10)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.0, blue: 0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.45), radius: 14, y: 6)

                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .scaleEffect(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.3), value: appeared)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabBarItem(icon: "house.fill", label: languageManager.localized("tab_home"), index: 0, color: Color(red: 0.89, green: 0.0, blue: 0.49))
            tabBarItem(icon: "calendar", label: languageManager.localized("tab_calendar"), index: 1, color: Color(red: 0.7, green: 0.4, blue: 0.95))
            tabBarItem(icon: "bubble.left.and.bubble.right.fill", label: languageManager.localized("tab_chat"), index: 2, color: Color(red: 0.2, green: 0.7, blue: 0.6))
            tabBarItem(icon: "gearshape.fill", label: languageManager.localized("tab_settings"), index: 3, color: Color(red: 0.45, green: 0.35, blue: 0.55))
        }
        .frame(height: 70)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.white.opacity(0.92))
                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.12), radius: 24, y: -6)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color(red: 0.7, green: 0.5, blue: 0.85).opacity(0.2), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }

    private func tabBarItem(icon: String, label: String, index: Int, color: Color) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                selectedTab = index
            }
        }) {
            KawaiiTabIcon(
                systemName: icon,
                label: label,
                isSelected: selectedTab == index,
                color: color
            )
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Helpers

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: Date())
    }

    private var remindersForToday: [Reminder] {
        let calendar = Calendar.current
        return pendingReminders.filter { reminder in
            guard let dueDate = reminder.dueDate else { return false }
            return calendar.isDateInToday(dueDate)
        }
    }

    private var upcomingReminders: [Reminder] {
        let calendar = Calendar.current
        return pendingReminders.filter { reminder in
            guard let dueDate = reminder.dueDate else { return false }
            return !calendar.isDateInToday(dueDate) && dueDate > Date()
        }.sorted { ($0.dueDate ?? Date()) < ($1.dueDate ?? Date()) }
    }

    // MARK: - Actions

    private func addReminder(title: String, icon: String, color: String, priority: Int, dueDate: Date?, notificationTime: Date?) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            let newReminder = Reminder(title: title, iconName: icon, iconColor: color, priority: priority, dueDate: dueDate, notificationTime: notificationTime)
            modelContext.insert(newReminder)

            if notificationTime != nil {
                notificationManager.scheduleNotification(for: newReminder)
            }
        }
    }

    private func toggleReminder(_ reminder: Reminder) {
        if !reminder.isCompleted {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                reminder.isCompleted = true
                reminder.completedAt = Date()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    notificationManager.cancelNotification(for: reminder)
                    modelContext.delete(reminder)
                }
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                reminder.isCompleted = false
                reminder.completedAt = nil
            }
        }
    }

    private func deleteReminder(_ reminder: Reminder) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            notificationManager.cancelNotification(for: reminder)
            modelContext.delete(reminder)
        }
    }
}

// MARK: - Language Picker Sheet

struct LanguagePickerSheet: View {
    @Bindable var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                ForEach(LanguageManager.availableLanguages, id: \.code) { lang in
                    let isSelected = languageManager.currentLanguage == lang.code
                    Button(action: {
                        languageManager.currentLanguage = lang.code
                        dismiss()
                    }) {
                        HStack(spacing: 14) {
                            Text(lang.flag)
                                .font(.system(size: 30))
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle()
                                        .fill(isSelected ? Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.08) : Color(red: 0.94, green: 0.92, blue: 0.97))
                                )

                            Text(lang.name)
                                .font(.system(size: 17, weight: isSelected ? .semibold : .medium))
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(Color(red: 0.89, green: 0.0, blue: 0.49))
                            } else {
                                Circle()
                                    .stroke(Color(red: 0.8, green: 0.75, blue: 0.85), lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(.white)
                                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(isSelected ? 0.1 : 0.05), radius: isSelected ? 12 : 8, y: isSelected ? 4 : 3)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(isSelected ? Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.25) : Color.clear, lineWidth: 1.5)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .background(Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea())
            .navigationTitle(languageManager.localized("settings_language"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Reminder.self, ChatMessage.self], inMemory: true)
}
