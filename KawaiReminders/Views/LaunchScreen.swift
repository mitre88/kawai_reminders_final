//
//  LaunchScreen.swift
//  KawaiReminders
//
//  Kawaii-themed launch screen with floating particles and elaborate animations
//

import SwiftUI

struct LaunchScreen: View {
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var titleOffset: CGFloat = 15
    @State private var sparkleRotation: Double = 0
    @State private var particlesVisible = false
    @State private var languageManager = LanguageManager.shared

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.82, blue: 0.9),
                    Color(red: 0.92, green: 0.72, blue: 1.0),
                    Color(red: 0.88, green: 0.78, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Floating particles
            if particlesVisible {
                FloatingParticles(count: 15)
                    .ignoresSafeArea()
                    .opacity(0.6)
            }

            VStack(spacing: 28) {
                // Logo
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.pink.opacity(0.25), .clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)

                    // Main circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.9), .white.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.3), radius: 20, y: 8)

                    // Kawaii face
                    KawaiiFace(
                        size: 90,
                        backgroundColor: Color(red: 1, green: 0.82, blue: 0.9),
                        secondaryColor: Color(red: 0.88, green: 0.7, blue: 0.98)
                    )

                    // Floating sparkles around logo
                    ForEach(0..<4, id: \.self) { i in
                        Image(systemName: "sparkle")
                            .font(.system(size: [10, 8, 12, 7][i]))
                            .foregroundStyle([Color.pink, .yellow, .purple, .mint][i])
                            .offset(
                                x: cos(Double(i) * .pi / 2 + sparkleRotation) * 65,
                                y: sin(Double(i) * .pi / 2 + sparkleRotation) * 65
                            )
                            .opacity(0.7)
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                // App name
                VStack(spacing: 8) {
                    Text(languageManager.localized("app_name"))
                        .font(.system(size: 38, weight: .heavy, design: .default))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.65, green: 0.0, blue: 0.4), Color(red: 0.45, green: 0.0, blue: 0.45)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .fixedSize(horizontal: false, vertical: true)
                        .shadow(color: Color(red: 0.89, green: 0.0, blue: 0.49).opacity(0.3), radius: 8, y: 2)
                        .padding(.top, 4)

                    Image(systemName: "sparkles")
                        .font(.system(size: 22))
                        .foregroundStyle(Color(red: 0.85, green: 0.6, blue: 0.1))
                }
                .opacity(titleOpacity)
                .offset(y: titleOffset)
            }
        }
        .onAppear {
            particlesVisible = true

            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }

            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                titleOpacity = 1.0
                titleOffset = 0
            }

            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                sparkleRotation = .pi * 2
            }
        }
    }
}

#Preview {
    LaunchScreen()
}
