//
//  ReminderCard.swift
//  KawaiReminders
//
//  Kawaii-styled reminder card with haptic feedback, swipe to delete,
//  full VoiceOver accessibility, and Dynamic Type support.
//

import SwiftUI
import UIKit

struct ReminderCard: View {
    let reminder: Reminder
    let onToggleComplete: () -> Void
    let onDelete: () -> Void

    @State private var isPressed = false
    @State private var showSparkles = false
    @State private var dragOffset: CGFloat = 0
    @State private var languageManager = LanguageManager.shared

    var body: some View {
        ZStack {
            // Delete background (revealed on swipe left)
            HStack {
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.red.opacity(0.15))
                    Image(systemName: "trash.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.red.opacity(0.7))
                }
                .frame(width: 70)
                .opacity(dragOffset < -20 ? min(1.0, (-dragOffset - 20) / 40.0) : 0)
            }

            // Card content
            HStack(spacing: 14) {
                KawaiiCategoryIcon(
                    iconName: reminder.iconName,
                    colorName: reminder.iconColor,
                    size: 44
                )
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(reminder.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(reminder.isCompleted ? Color(red: 0.6, green: 0.55, blue: 0.65) : Color(red: 0.15, green: 0.08, blue: 0.22))
                        .strikethrough(reminder.isCompleted, color: Color(red: 0.6, green: 0.55, blue: 0.65).opacity(0.6))
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)

                    if let dueDate = reminder.dueDate {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text(relativeDateString(dueDate))
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(isOverdue(dueDate) ? Color(red: 0.9, green: 0.25, blue: 0.3) : Color(red: 0.5, green: 0.4, blue: 0.6))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if reminder.priority > 0 && !reminder.isCompleted {
                    priorityBadge
                }

                Button(action: {
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()

                    if !reminder.isCompleted {
                        showSparkles = true
                    }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        onToggleComplete()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(reminder.isCompleted ? completedGradient : AnyShapeStyle(Color.clear))
                            .frame(width: 34, height: 34)

                        Image(systemName: reminder.isCompleted ? "checkmark" : "")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)

                        if !reminder.isCompleted {
                            Circle()
                                .stroke(Color.pink.opacity(0.4), lineWidth: 2)
                                .frame(width: 34, height: 34)
                        }

                        if showSparkles {
                            CompletionSparkles()
                        }
                    }
                }
                .accessibilityLabel(
                    reminder.isCompleted
                        ? languageManager.localized("uncomplete")
                        : languageManager.localized("complete")
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(cardBackground)
            .offset(x: dragOffset)
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onChanged { value in
                        // Only allow left swipe
                        if value.translation.width < 0 {
                            dragOffset = max(value.translation.width, -80)
                        }
                    }
                    .onEnded { value in
                        if value.translation.width < -60 {
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.warning)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                onDelete()
                            }
                        } else {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                dragOffset = 0
                            }
                        }
                    }
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0.5, pressing: { pressing in
            isPressed = pressing
        }) {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                onDelete()
            }
        }
        .onChange(of: showSparkles) {
            if showSparkles {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    showSparkles = false
                }
            }
        }
        // Accessibility: full card description for VoiceOver
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityHint(reminder.isCompleted ? languageManager.localized("uncomplete") : languageManager.localized("complete"))
        .accessibilityAddTraits(reminder.isCompleted ? .isSelected : [])
        .accessibilityAction(named: languageManager.localized("delete")) {
            onDelete()
        }
        .accessibilityAction(named: reminder.isCompleted ? languageManager.localized("uncomplete") : languageManager.localized("complete")) {
            onToggleComplete()
        }
    }

    // MARK: - Subviews

    private var priorityBadge: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(priorityColor)
                .frame(width: 6, height: 6)
            if reminder.priority == 2 {
                Text("!")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(priorityColor)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(priorityColor.opacity(0.12))
        )
        .accessibilityLabel(reminder.priority == 2 ? languageManager.localized("priority_high") : languageManager.localized("priority_medium"))
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(.white.opacity(reminder.isCompleted ? 0.75 : 0.95))
            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08), radius: 12, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 0.7, green: 0.5, blue: 0.85).opacity(0.15), Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            )
    }

    // MARK: - Computed Properties

    private var completedGradient: AnyShapeStyle {
        AnyShapeStyle(LinearGradient(
            colors: [Color(red: 0.3, green: 0.85, blue: 0.7), Color(red: 0.25, green: 0.7, blue: 0.65)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ))
    }

    private var priorityColor: Color {
        switch reminder.priority {
        case 2: return Color(red: 1, green: 0.35, blue: 0.4)
        case 1: return Color(red: 1, green: 0.7, blue: 0.3)
        default: return .clear
        }
    }

    private var accessibilityDescription: String {
        var parts: [String] = [reminder.title]

        if let dueDate = reminder.dueDate {
            parts.append("\(languageManager.localized("set_due_date")): \(relativeDateString(dueDate))")
        }

        let priorityLabel: String
        switch reminder.priority {
        case 2: priorityLabel = languageManager.localized("priority_high")
        case 1: priorityLabel = languageManager.localized("priority_medium")
        default: priorityLabel = ""
        }
        if !priorityLabel.isEmpty { parts.append(priorityLabel) }

        if reminder.isCompleted {
            parts.append(languageManager.localized("section_completed"))
        }

        return parts.joined(separator: ", ")
    }

    // MARK: - Helpers

    private func relativeDateString(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return languageManager.localized("today")
        } else if calendar.isDateInTomorrow(date) {
            return languageManager.localized("tomorrow")
        } else if calendar.isDateInYesterday(date) {
            return languageManager.localized("yesterday")
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    private func isOverdue(_ date: Date) -> Bool {
        date < Date() && !Calendar.current.isDateInToday(date)
    }
}
