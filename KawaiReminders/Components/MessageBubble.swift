//
//  MessageBubble.swift
//  KawaiReminders
//
//  Kawaii-styled chat message bubble with full VoiceOver accessibility.
//

import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
    let isLatest: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isFromUser {
                Spacer(minLength: 60)
            }

            if !message.isFromUser {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.3, blue: 0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)
                        .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.25), radius: 6, y: 2)

                    Image(systemName: "sparkles")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)
                }
                .accessibilityHidden(true)
            }

            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 5) {
                Text(message.content)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(message.isFromUser ? .white : Color(red: 0.12, green: 0.08, blue: 0.18))
                    .lineSpacing(4)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(bubbleBackground)
                    .clipShape(BubbleShape(isFromUser: message.isFromUser))
                    .shadow(
                        color: message.isFromUser
                            ? Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.2)
                            : Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08),
                        radius: 10, y: 4
                    )

                Text(timeString)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(red: 0.4, green: 0.3, blue: 0.5))
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(message.isFromUser ? "You" : "Sakura"): \(message.content), \(timeString)")

            if !message.isFromUser {
                Spacer(minLength: 60)
            }
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if message.isFromUser {
            LinearGradient(
                colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.0, blue: 0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            Color.white.opacity(0.95)
        }
    }

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: message.createdAt)
    }
}

// MARK: - Custom Bubble Shape

struct BubbleShape: Shape {
    let isFromUser: Bool

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 18
        let tailSize: CGFloat = 6
        var path = Path()

        if isFromUser {
            path.addRoundedRect(
                in: CGRect(x: 0, y: 0, width: rect.width - tailSize, height: rect.height),
                cornerSize: CGSize(width: radius, height: radius),
                style: .continuous
            )
            path.move(to: CGPoint(x: rect.width - tailSize, y: rect.height - 12))
            path.addQuadCurve(
                to: CGPoint(x: rect.width, y: rect.height),
                control: CGPoint(x: rect.width - 2, y: rect.height - 4)
            )
            path.addQuadCurve(
                to: CGPoint(x: rect.width - tailSize - 4, y: rect.height),
                control: CGPoint(x: rect.width - tailSize, y: rect.height)
            )
        } else {
            path.addRoundedRect(
                in: CGRect(x: tailSize, y: 0, width: rect.width - tailSize, height: rect.height),
                cornerSize: CGSize(width: radius, height: radius),
                style: .continuous
            )
            path.move(to: CGPoint(x: tailSize, y: rect.height - 12))
            path.addQuadCurve(
                to: CGPoint(x: 0, y: rect.height),
                control: CGPoint(x: 2, y: rect.height - 4)
            )
            path.addQuadCurve(
                to: CGPoint(x: tailSize + 4, y: rect.height),
                control: CGPoint(x: tailSize, y: rect.height)
            )
        }

        return path
    }
}

// MARK: - Typing Indicator

struct TypingIndicator: View {
    @State private var dotOffset: [CGFloat] = [0, 0, 0]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.3, blue: 0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 34, height: 34)
                    .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.25), radius: 6, y: 2)

                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color(red: 0.7, green: 0.4, blue: 0.85).opacity(0.5))
                        .frame(width: 7, height: 7)
                        .offset(y: dotOffset[index])
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.95))
            .clipShape(BubbleShape(isFromUser: false))
            .shadow(color: Color(red: 0.2, green: 0.1, blue: 0.3).opacity(0.08), radius: 8, y: 3)

            Spacer()
        }
        .padding(.horizontal, 16)
        .onAppear {
            for i in 0..<3 {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true).delay(Double(i) * 0.15)) {
                    dotOffset[i] = -4
                }
            }
        }
    }
}
