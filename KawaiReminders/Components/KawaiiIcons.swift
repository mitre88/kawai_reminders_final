//
//  KawaiiIcons.swift
//  KawaiReminders
//
//  Custom kawaii-styled icon compositions replacing generic emojis
//  Hand-crafted with SF Symbols + SwiftUI shapes for a unique feminine aesthetic
//

import SwiftUI

// MARK: - Kawaii Face Base

struct KawaiiFace: View {
    var size: CGFloat = 48
    var backgroundColor: Color = .pink
    var secondaryColor: Color = .purple

    var body: some View {
        ZStack {
            // Body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [backgroundColor.opacity(0.9), secondaryColor.opacity(0.7)],
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)

            // Eyes
            HStack(spacing: size * 0.18) {
                KawaiiEye(size: size * 0.12)
                KawaiiEye(size: size * 0.12)
            }
            .offset(y: -size * 0.04)

            // Mouth
            KawaiiSmile(width: size * 0.2, height: size * 0.08)
                .offset(y: size * 0.12)

            // Blush marks
            HStack(spacing: size * 0.35) {
                Circle()
                    .fill(Color.pink.opacity(0.5))
                    .frame(width: size * 0.12, height: size * 0.08)
                Circle()
                    .fill(Color.pink.opacity(0.5))
                    .frame(width: size * 0.12, height: size * 0.08)
            }
            .offset(y: size * 0.08)
        }
    }
}

struct KawaiiEye: View {
    var size: CGFloat

    var body: some View {
        Ellipse()
            .fill(Color(white: 0.15))
            .frame(width: size, height: size * 1.2)
            .overlay(
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.4, height: size * 0.4)
                    .offset(x: size * 0.15, y: -size * 0.2)
            )
    }
}

struct KawaiiSmile: View {
    var width: CGFloat
    var height: CGFloat

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addQuadCurve(
                to: CGPoint(x: width, y: 0),
                control: CGPoint(x: width / 2, y: height * 2)
            )
        }
        .stroke(Color(white: 0.15), lineWidth: 1.5)
        .frame(width: width, height: height)
    }
}

// MARK: - Header Kawaii Characters

struct KawaiiCakeCharacter: View {
    var size: CGFloat = 60
    @State private var bounce = false

    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(Color.pink.opacity(0.2))
                .frame(width: size * 1.3, height: size * 1.3)
                .blur(radius: 8)

            // Base circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.85, blue: 0.9), Color(red: 1, green: 0.7, blue: 0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: .pink.opacity(0.3), radius: 8, y: 4)

            // Cake icon
            Image(systemName: "birthday.cake.fill")
                .font(.system(size: size * 0.38))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.pink, .purple.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .offset(y: -size * 0.06)

            // Kawaii eyes
            HStack(spacing: size * 0.14) {
                KawaiiEye(size: size * 0.06)
                KawaiiEye(size: size * 0.06)
            }
            .offset(y: size * 0.14)

            // Blush
            HStack(spacing: size * 0.28) {
                Ellipse()
                    .fill(Color.pink.opacity(0.4))
                    .frame(width: size * 0.1, height: size * 0.06)
                Ellipse()
                    .fill(Color.pink.opacity(0.4))
                    .frame(width: size * 0.1, height: size * 0.06)
            }
            .offset(y: size * 0.2)

            // Sparkle
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.14))
                .foregroundStyle(.yellow)
                .offset(x: size * 0.35, y: -size * 0.3)
                .opacity(bounce ? 1 : 0.3)
        }
        .scaleEffect(bounce ? 1.05 : 1.0)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                bounce = true
            }
        }
    }
}

struct KawaiiBalloonCharacter: View {
    var size: CGFloat = 50
    @State private var floatOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // String
            Rectangle()
                .fill(Color.purple.opacity(0.4))
                .frame(width: 1.5, height: size * 0.3)
                .offset(y: size * 0.4)

            // Balloon body
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.9, green: 0.7, blue: 1.0), Color(red: 0.75, green: 0.5, blue: 0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.7, height: size * 0.85)
                .shadow(color: .purple.opacity(0.3), radius: 6, y: 3)

            // Shine
            Ellipse()
                .fill(.white.opacity(0.4))
                .frame(width: size * 0.15, height: size * 0.22)
                .offset(x: -size * 0.12, y: -size * 0.15)

            // Kawaii face
            VStack(spacing: size * 0.04) {
                HStack(spacing: size * 0.1) {
                    Circle()
                        .fill(Color(white: 0.15))
                        .frame(width: size * 0.06, height: size * 0.06)
                    Circle()
                        .fill(Color(white: 0.15))
                        .frame(width: size * 0.06, height: size * 0.06)
                }

                // Little w mouth
                Text("w")
                    .font(.system(size: size * 0.1, weight: .bold))
                    .foregroundStyle(Color(white: 0.2))
            }
            .offset(y: -size * 0.02)
        }
        .offset(y: floatOffset)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                floatOffset = -6
            }
        }
    }
}

struct KawaiiGiftCharacter: View {
    var size: CGFloat = 60
    @State private var wiggle = false

    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(Color.mint.opacity(0.15))
                .frame(width: size * 1.3, height: size * 1.3)
                .blur(radius: 8)

            // Base
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.75, green: 0.95, blue: 0.9), Color(red: 0.6, green: 0.85, blue: 0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: .mint.opacity(0.3), radius: 8, y: 4)

            // Gift icon
            Image(systemName: "gift.fill")
                .font(.system(size: size * 0.35))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.mint, .teal],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .offset(y: -size * 0.06)

            // Kawaii eyes (happy closed eyes)
            HStack(spacing: size * 0.14) {
                KawaiiClosedEye(width: size * 0.08)
                KawaiiClosedEye(width: size * 0.08)
            }
            .offset(y: size * 0.14)

            // Sparkles
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.12))
                .foregroundStyle(.yellow)
                .offset(x: -size * 0.35, y: -size * 0.25)

            Image(systemName: "sparkle")
                .font(.system(size: size * 0.09))
                .foregroundStyle(.yellow.opacity(0.7))
                .offset(x: size * 0.3, y: -size * 0.35)
        }
        .rotationEffect(.degrees(wiggle ? 3 : -3))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                wiggle = true
            }
        }
    }
}

struct KawaiiClosedEye: View {
    var width: CGFloat

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: width * 0.5))
            path.addQuadCurve(
                to: CGPoint(x: width, y: width * 0.5),
                control: CGPoint(x: width / 2, y: 0)
            )
        }
        .stroke(Color(white: 0.15), lineWidth: 1.5)
        .frame(width: width, height: width)
    }
}

struct KawaiiStarCharacter: View {
    var size: CGFloat = 45
    @State private var sparkle = false

    var body: some View {
        ZStack {
            Image(systemName: "star.fill")
                .font(.system(size: size * 0.7))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.9, blue: 0.5), Color(red: 1, green: 0.75, blue: 0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .yellow.opacity(0.4), radius: 6, y: 2)

            // Face on star
            VStack(spacing: size * 0.02) {
                HStack(spacing: size * 0.08) {
                    Circle()
                        .fill(Color(white: 0.15))
                        .frame(width: size * 0.05, height: size * 0.05)
                    Circle()
                        .fill(Color(white: 0.15))
                        .frame(width: size * 0.05, height: size * 0.05)
                }
                Circle()
                    .fill(Color(white: 0.15))
                    .frame(width: size * 0.04, height: size * 0.03)
            }
            .offset(y: -size * 0.02)
        }
        .scaleEffect(sparkle ? 1.1 : 0.95)
        .opacity(sparkle ? 1.0 : 0.8)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                sparkle = true
            }
        }
    }
}

// MARK: - Tab Bar Icons

struct KawaiiTabIcon: View {
    let systemName: String
    let label: String
    let isSelected: Bool
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(color.opacity(0.12))
                        .frame(width: 42, height: 36)
                }

                Image(systemName: systemName)
                    .font(.system(size: 22, weight: isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? color : Color(red: 0.35, green: 0.3, blue: 0.4))
                    .symbolEffect(.bounce, value: isSelected)
            }

            Text(label)
                .font(.system(size: 10, weight: isSelected ? .bold : .medium, design: .default))
                .foregroundStyle(isSelected ? color : Color(red: 0.35, green: 0.3, blue: 0.4))
        }
    }
}

// MARK: - Reminder Category Icons

struct KawaiiCategoryIcon: View {
    let iconName: String
    let colorName: String
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: size * 1.15, height: size * 1.15)
                .blur(radius: 4)

            // Main circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [iconColor, iconColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: iconColor.opacity(0.35), radius: 6, y: 3)

            // Icon
            Image(systemName: iconName)
                .font(.system(size: size * 0.45, weight: .medium))
                .foregroundStyle(.white)

            // Shine
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.35), .clear],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
                .frame(width: size, height: size)
        }
    }

    private var iconColor: Color {
        switch colorName {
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

// MARK: - Completion Sparkle Effect

struct CompletionSparkles: View {
    @State private var animate = false
    let particleCount = 8

    var body: some View {
        ZStack {
            ForEach(0..<particleCount, id: \.self) { index in
                let angle = Double(index) / Double(particleCount) * 2 * .pi
                Image(systemName: "sparkle")
                    .font(.system(size: 8))
                    .foregroundStyle(index % 2 == 0 ? Color.pink : Color.yellow)
                    .offset(
                        x: animate ? cos(angle) * 24 : 0,
                        y: animate ? sin(angle) * 24 : 0
                    )
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 0.2 : 1.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animate = true
            }
        }
    }
}
