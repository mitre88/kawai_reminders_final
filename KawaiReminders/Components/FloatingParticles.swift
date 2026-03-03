//
//  FloatingParticles.swift
//  KawaiReminders
//
//  Ambient floating particles for kawaii background atmosphere
//

import SwiftUI

struct FloatingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: Double
    var symbol: String
}

struct FloatingParticles: View {
    let particleCount: Int
    @State private var particles: [FloatingParticle] = []
    @State private var animate = false

    private let symbols = ["sparkle", "star.fill", "heart.fill", "diamond.fill"]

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
                            y: animate ? -particle.size : geometry.size.height + particle.size
                        )
                        .animation(
                            .linear(duration: particle.speed)
                            .repeatForever(autoreverses: false),
                            value: animate
                        )
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                animate = true
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { _ in
            FloatingParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 4...10),
                opacity: Double.random(in: 0.12...0.25),
                speed: Double.random(in: 10...25),
                symbol: symbols.randomElement() ?? "sparkle"
            )
        }
    }
}

// MARK: - Sparkle Burst (for completions)

struct SparkleBurst: View {
    @State private var particles: [(id: Int, angle: Double, distance: CGFloat)] = []
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Image(systemName: "sparkle")
                    .font(.system(size: CGFloat.random(in: 6...10)))
                    .foregroundStyle(
                        [Color.pink, .yellow, .purple, .mint].randomElement() ?? .pink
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
    }
}
