//
//  ContentView.swift
//  KawaiReminders
//
//  Main view using native TabView (iOS 26 Liquid Glass automatic on tab bar)
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var reminders: [Reminder]

    @StateObject private var aiService = AppleIntelligenceService()
    @StateObject private var notificationManager = NotificationManager.shared
    @AppStorage("selected_theme") private var selectedThemeID = AppTheme.kawaii.rawValue

    @State private var showAddReminder = false
    @State private var pendingExpanded = true
    @State private var completedExpanded = true
    @State private var selectedTab = 0
    @State private var appeared = false
    @State private var didApplyLaunchConfiguration = false
    @State private var settingsPath: [SettingsDestination] = []
    @State private var languageManager = LanguageManager.shared

    private let launchConfiguration = AppLaunchConfiguration.current

    var pendingReminders: [Reminder] {
        aiService.reprioritizeReminders(reminders.filter { !$0.isCompleted })
    }

    var completedReminders: [Reminder] {
        reminders.filter { $0.isCompleted }.sorted { $0.completedAt ?? Date() > $1.completedAt ?? Date() }
    }

    private var currentTheme: AppTheme {
        AppTheme(rawValue: selectedThemeID) ?? .kawaii
    }

    var body: some View {
        // Native TabView: iOS 26 applies Liquid Glass to tab bar automatically
        TabView(selection: $selectedTab) {
            Tab(languageManager.localized("tab_home"), systemImage: "house.fill", value: 0) {
                homeTab
            }
            Tab(languageManager.localized("tab_calendar"), systemImage: "calendar", value: 1) {
                calendarTab
            }
            Tab(languageManager.localized("tab_chat"), systemImage: "bubble.left.and.bubble.right.fill", value: 2) {
                ChatView()
            }
            Tab(languageManager.localized("tab_settings"), systemImage: "gearshape.fill", value: 3) {
                settingsTab
            }
        }
        .tint(currentTheme.accentColor)
        .sheet(isPresented: $showAddReminder) {
            AddReminderView { title, icon, color, priority, dueDate, notificationTime in
                addReminder(title: title, icon: icon, color: color, priority: priority, dueDate: dueDate, notificationTime: notificationTime)
            }
        }
        .onOpenURL { url in
            // Deep link navigation: kawaireminders://tab/settings/theme etc.
            guard let host = url.host else { return }
            switch host {
            case "tab":
                let pathComponents = Array(url.pathComponents.dropFirst())
                guard let firstComponent = pathComponents.first else { return }

                switch firstComponent {
                case "home":
                    selectedTab = AppScreenTab.home.selection
                case "calendar":
                    selectedTab = AppScreenTab.calendar.selection
                case "chat":
                    selectedTab = AppScreenTab.chat.selection
                case "settings":
                    selectedTab = AppScreenTab.settings.selection
                    if let routeValue = pathComponents.dropFirst().first,
                       let destination = SettingsDestination(routeValue: routeValue) {
                        settingsPath = [destination]
                    } else {
                        settingsPath.removeAll()
                    }
                default:
                    break
                }
            default:
                break
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
        .task {
            guard !didApplyLaunchConfiguration else { return }
            didApplyLaunchConfiguration = true

            if let settingsDestination = launchConfiguration.settingsDestination {
                selectedTab = AppScreenTab.settings.selection
                try? await Task.sleep(for: .milliseconds(300))
                settingsPath = [settingsDestination]
                return
            }

            if let tab = launchConfiguration.tab {
                selectedTab = tab.selection
            }
        }
        .onChange(of: selectedTab) { _, newValue in
            if newValue != AppScreenTab.settings.selection {
                settingsPath.removeAll()
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: currentTheme.gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    // MARK: - Home Tab

    private var homeTab: some View {
        ZStack {
            backgroundGradient
            FloatingParticles(count: 10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 0) {
                    KawaiiHeader()
                        .padding(.bottom, 16)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -20)

                    VStack(spacing: 20) {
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

                        if reminders.isEmpty {
                            emptyState
                                .transition(.scale(scale: 0.9).combined(with: .opacity))
                        }
                    }
                    .padding(.bottom, 32)
                }
            }

            // FAB
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    fabButton
                        .padding(.trailing, 24)
                        .padding(.bottom, 16)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Calendar Tab

    private var calendarTab: some View {
        ZStack {
            backgroundGradient
            FloatingParticles(count: 6)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 6) {
                        Text(languageManager.localized("today"))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                        Text(formattedDate)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08)))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)

                    VStack(spacing: 16) {
                        let todayReminders = remindersForToday
                        if todayReminders.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 40))
                                    .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55).opacity(0.6))
                                Text(languageManager.localized("calendar_nothing_today"))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55).opacity(0.7))
                            }
                            .padding(.top, 60)
                            .accessibilityElement(children: .combine)
                        } else {
                            ForEach(todayReminders) { reminder in
                                ReminderCard(
                                    reminder: reminder,
                                    onToggleComplete: { toggleReminder(reminder) },
                                    onDelete: { deleteReminder(reminder) }
                                )
                                .padding(.horizontal, 20)
                            }
                        }

                        let upcoming = upcomingReminders
                        if !upcoming.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(languageManager.localized("calendar_upcoming"))
                                    .font(.system(size: 18, weight: .bold))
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
                    .padding(.bottom, 32)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Settings Tab

    private var settingsTab: some View {
        NavigationStack(path: $settingsPath) {
            ZStack {
                Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        Text(languageManager.localized("settings_title"))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 20)

                        VStack(spacing: 16) {
                            Button(action: { openSettingsDestination(.notifications) }) {
                                settingsRow(
                                    icon: "bell.badge.fill",
                                    color: .pink,
                                    title: languageManager.localized("settings_notifications"),
                                    subtitle: notificationManager.permissionGranted
                                        ? languageManager.localized("settings_notifications_on")
                                        : languageManager.localized("settings_notifications_off")
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("settings_notifications")
                            .accessibilityLabel("\(languageManager.localized("settings_notifications")): \(notificationManager.permissionGranted ? languageManager.localized("settings_notifications_on") : languageManager.localized("settings_notifications_off"))")
                            .accessibilityHint("Double tap to manage notifications")

                            Button(action: { openSettingsDestination(.appleIntelligence) }) {
                                settingsRow(icon: "brain.head.profile.fill", color: .purple, title: languageManager.localized("settings_ai"), subtitle: languageManager.localized("settings_ai_subtitle"))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("settings_ai")
                            .accessibilityLabel("\(languageManager.localized("settings_ai")): \(languageManager.localized("settings_ai_subtitle"))")
                            .accessibilityHint("Double tap to learn about Apple Intelligence features")

                            Button(action: { openSettingsDestination(.theme) }) {
                                settingsRow(icon: "paintpalette.fill", color: .mint, title: languageManager.localized("settings_theme"), subtitle: currentTheme.displayName)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("settings_theme")
                            .accessibilityLabel("\(languageManager.localized("settings_theme")): \(currentTheme.displayName)")
                            .accessibilityHint("Double tap to change theme")

                            Button(action: { openSettingsDestination(.language) }) {
                                settingsRow(icon: "globe", color: .blue, title: languageManager.localized("settings_language"), subtitle: languageManager.displayName)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("settings_language")
                            .accessibilityLabel("\(languageManager.localized("settings_language")): \(languageManager.displayName)")
                            .accessibilityHint("Double tap to change language")

                            statsSection
                        }
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationDestination(for: SettingsDestination.self) { destination in
                switch destination {
                case .notifications:
                    NotificationSettingsSheet(notificationManager: notificationManager, languageManager: languageManager)
                case .appleIntelligence:
                    AISettingsSheet(languageManager: languageManager)
                case .theme:
                    ThemeSettingsSheet(languageManager: languageManager)
                case .language:
                    LanguagePickerSheet(languageManager: languageManager)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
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
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(red: 0.7, green: 0.6, blue: 0.8))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.95))
                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 10, y: 4)
        )
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 20)
    }

    private var statsSection: some View {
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
        .accessibilityElement(children: .contain)
    }

    private func statCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(red: 0.4, green: 0.3, blue: 0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(color.opacity(0.06))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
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
            .accessibilityHidden(true)

            Text(languageManager.localized("empty_state_title"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

            Text(languageManager.localized("empty_state_message"))
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
        .accessibilityElement(children: .combine)
    }

    // MARK: - FAB

    private var fabButton: some View {
        Button(action: { showAddReminder = true }) {
            ZStack {
                Circle()
                    .fill(currentTheme.accentColor.opacity(0.28))
                    .frame(width: 72, height: 72)
                    .blur(radius: 10)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [currentTheme.accentColor, currentTheme.supportingAccentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: currentTheme.accentColor.opacity(0.4), radius: 14, y: 6)

                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .scaleEffect(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.3), value: appeared)
        .accessibilityLabel(languageManager.localized("add_reminder_title"))
        .accessibilityHint("Double tap to add a new reminder")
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
                notificationManager.cancelNotification(for: reminder)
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

    private func openSettingsDestination(_ destination: SettingsDestination) {
        settingsPath = [destination]
    }
}

// MARK: - Language Picker Sheet

struct LanguagePickerSheet: View {
    @Bindable var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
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
                            .accessibilityHidden(true)

                        Text(lang.name)
                            .font(.system(size: 17, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                        Spacer()

                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundStyle(Color(red: 0.89, green: 0.0, blue: 0.49))
                                .accessibilityLabel("Selected")
                        } else {
                            Circle()
                                .stroke(Color(red: 0.8, green: 0.75, blue: 0.85), lineWidth: 1.5)
                                .frame(width: 22, height: 22)
                                .accessibilityHidden(true)
                        }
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
                .buttonStyle(.plain)
                .accessibilityLabel(lang.name)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .background(Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea())
        .navigationTitle(languageManager.localized("settings_language"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Notification Settings Sheet

struct NotificationSettingsSheet: View {
    @ObservedObject var notificationManager: NotificationManager
    var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            // Status icon
            ZStack {
                Circle()
                    .fill(notificationManager.permissionGranted ? Color.pink.opacity(0.12) : Color.gray.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: notificationManager.permissionGranted ? "bell.badge.fill" : "bell.slash.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(notificationManager.permissionGranted ? Color.pink : Color.gray)
            }
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(languageManager.localized("settings_notifications"))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                Text(notificationManager.permissionGranted
                    ? languageManager.localized("settings_notifications_on")
                    : languageManager.localized("settings_notifications_off"))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 12) {
                if notificationManager.permissionGranted {
                    Label("Kawai Reminders can send you timely alerts for your tasks.", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(red: 0.2, green: 0.6, blue: 0.3))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    Button(action: openSystemSettings) {
                        Label("Open Notification Settings", systemImage: "arrow.up.right.square")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(red: 0.89, green: 0.0, blue: 0.49))
                            )
                    }
                    .padding(.horizontal, 20)
                    .accessibilityLabel("Open system notification settings")
                } else {
                    Label("Enable notifications to get reminders for your tasks at the right time.", systemImage: "bell.badge")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    Button(action: {
                        Task {
                            let granted = await notificationManager.requestPermission()
                            if !granted {
                                openSystemSettings()
                            }
                            dismiss()
                        }
                    }) {
                        Label("Enable Notifications", systemImage: "bell.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(red: 0.89, green: 0.0, blue: 0.49))
                            )
                    }
                    .padding(.horizontal, 20)
                    .accessibilityLabel("Enable notifications")
                }
            }

            Spacer()
        }
        .padding(.top, 32)
        .background(Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea())
        .navigationTitle(languageManager.localized("settings_notifications"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - AI Settings Sheet

struct AISettingsSheet: View {
    var languageManager: LanguageManager

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header icon
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.12))
                        .frame(width: 80, height: 80)
                    Image(systemName: "brain.head.profile.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(Color.purple)
                }
                .accessibilityHidden(true)
                .padding(.top, 32)

                VStack(spacing: 8) {
                    Text(languageManager.localized("settings_ai"))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                    Text(languageManager.localized("settings_ai_subtitle"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)

                VStack(spacing: 14) {
                    featureRow(
                        icon: "text.bubble.fill",
                        color: .purple,
                        title: "Kawaii AI Chat",
                        description: "Chat with Sakura, your kawaii AI assistant powered by Apple Intelligence. 100% on-device."
                    )
                    featureRow(
                        icon: "list.bullet.clipboard.fill",
                        color: .pink,
                        title: "Smart Prioritization",
                        description: "Reminders are automatically prioritized by urgency and due date."
                    )
                    featureRow(
                        icon: "lock.shield.fill",
                        color: .mint,
                        title: "Privacy First",
                        description: "All AI processing happens on your device. Your data never leaves your iPhone or iPad."
                    )
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 32)
            }
        }
        .background(Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea())
        .navigationTitle(languageManager.localized("settings_ai"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func featureRow(icon: String, color: Color, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(color)
            }
            .accessibilityHidden(true)
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                Text(description)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color(red: 0.5, green: 0.4, blue: 0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.95))
                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.06), radius: 8, y: 3)
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Theme Settings Sheet

struct ThemeSettingsSheet: View {
    var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @AppStorage("selected_theme") private var selectedThemeID = AppTheme.kawaii.rawValue

    var body: some View {
        VStack(spacing: 0) {
            Text(languageManager.localized("settings_theme"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))
                .padding(.top, 32)
                .padding(.bottom, 24)

            VStack(spacing: 14) {
                ForEach(AppTheme.allCases) { theme in
                    let isSelected = selectedThemeID == theme.id
                    Button(action: {
                        selectedThemeID = theme.id
                        dismiss()
                    }) {
                        HStack(spacing: 14) {
                            LinearGradient(
                                colors: Array(theme.gradientColors.prefix(2)),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                Image(systemName: theme.iconName)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundStyle(.white)
                            )
                            .accessibilityHidden(true)

                            Text(theme.displayName)
                                .font(.system(size: 16, weight: isSelected ? .semibold : .medium))
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(Color(red: 0.89, green: 0.0, blue: 0.49))
                                    .accessibilityLabel("Selected")
                            } else {
                                Circle()
                                    .stroke(Color(red: 0.8, green: 0.75, blue: 0.85), lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(.white)
                                .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(isSelected ? 0.1 : 0.05),
                                        radius: isSelected ? 12 : 8,
                                        y: isSelected ? 4 : 3)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(isSelected ? Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.25) : Color.clear, lineWidth: 1.5)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(theme.displayName)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .background(Color(red: 0.97, green: 0.95, blue: 0.99).ignoresSafeArea())
        .navigationTitle(languageManager.localized("settings_theme"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Reminder.self, ChatMessage.self], inMemory: true)
}
