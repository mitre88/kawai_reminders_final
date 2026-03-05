//
//  FloatingParticles.swift
//  KawaiReminders
//
//  Ambient floating particles for kawaii background atmosphere.
//  Fixed animation direction: particles float upward from bottom.
//  Uses TimelineView for smooth, performance-efficient animation.
//

import SwiftUI

struct FloatingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var startY: CGFloat      // Starting Y (below screen)
    var size: CGFloat
    var opacity: Double
    var duration: Double     // Total float duration
    var delay: Double        // Animation start delay
    var symbol: String
}

struct FloatingParticles: View {
    let particleCount: Int
    @State private var particles: [FloatingParticle] = []
    @State private var animate = false

    private let symbols = ["sparkle", "star.fill", "heart.fill", "circle.fill"]

    init(count: Int = 12) {
        self.particleCount = count
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Image(systemName: particle.symbol)
                        .font(.system(size: particle.size))
                        .foregroundStyle(Color(red: 0.7, green: 0.4, blue: 0.85).opacity(particle.opacity))
                        .position(
                            x: particle.x,
                            y: animate
                                ? -particle.size - 20
                                : geometry.size.height + particle.size + CGFloat(particle.delay * 30)
                        )
                        .animation(
                            .linear(duration: particle.duration)
                            .repeatForever(autoreverses: false)
                            .delay(particle.delay),
                            value: animate
                        )
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                // Small delay to ensure particles are placed before animation starts
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    animate = true
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { i in
            FloatingParticle(
                x: CGFloat.random(in: 0...size.width),
                startY: size.height + CGFloat.random(in: 0...50),
                size: CGFloat.random(in: 4...10),
                opacity: Double.random(in: 0.08...0.22),
                duration: Double.random(in: 12...28),
                delay: Double(i) * (20.0 / Double(particleCount)),
                symbol: symbols.randomElement() ?? "sparkle"
            )
        }
    }
}

// MARK: - Sparkle Burst (for task completions)

struct SparkleBurst: View {
    @State private var particles: [(id: Int, angle: Double, distance: CGFloat)] = []
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Image(systemName: "sparkle")
                    .font(.system(size: CGFloat.random(in: 6...10)))
                    .foregroundStyle(
                        [Color.pink, .yellow, .purple, .mint][particle.id % 4]
                    )
                    .offset(
                        x: animate ? cos(particle.angle) * particle.distance : 0,
                        y: animate ? sin(particle.angle) * particle.distance : 0
                    )
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 0.3 : 1.2)
            }
        }
        .onAppear {
            particles = (0..<12).map { i in
                (id: i, angle: Double(i) * (2 * .pi / 12), distance: CGFloat.random(in: 20...40))
            }
            withAnimation(.easeOut(duration: 0.7)) {
                animate = true
            }
        }
        .accessibilityHidden(true)
    }
}
