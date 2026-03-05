//
//  KawaiiHeader.swift
//  KawaiReminders
//
//  Kawaii header with localized greeting, dynamic date, and VoiceOver support.
//

import SwiftUI

struct KawaiiHeader: View {
    @State private var appeared = false
    @State private var languageManager = LanguageManager.shared

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 4) {
                Text(greeting)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                    .accessibilityHidden(true) // Combined with title below

                Text(languageManager.localized("today"))
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.3))

                Text(formattedDate)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(red: 0.45, green: 0.3, blue: 0.55))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08))
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.bottom, 4)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.3), value: appeared)
        }
        .padding(.top, 8)
        .onAppear {
            appeared = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(greeting). \(languageManager.localized("today")), \(formattedDate)")
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return languageManager.localized("greeting_morning")
        case 12..<18: return languageManager.localized("greeting_afternoon")
        default: return languageManager.localized("greeting_evening")
        }
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM"
        return formatter.string(from: Date())
    }
}
