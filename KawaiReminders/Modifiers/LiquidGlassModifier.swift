//
//  LiquidGlassModifier.swift
//  KawaiReminders
//
//  iOS 26 Liquid Glass - uses native .glassEffect() API where applicable.
//  For content cards (not navigation controls), uses standard materials
//  per Apple HIG: Liquid Glass is only for navigation/control elements.
//

import SwiftUI

// MARK: - Liquid Glass for Navigation Controls (iOS 26 native)

struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            // Fallback: standard material
            content
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.5), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
        }
    }
}

// MARK: - Content Card Modifier (standard material - correct HIG usage)

struct LiquidGlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.regularMaterial)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.6), Color.purple.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            )
    }
}

// MARK: - Interactive Glass Modifier (for FABs and floating controls)

struct InteractiveGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 30

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            content
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.thinMaterial)
                        .shadow(color: Color.black.opacity(0.1), radius: 14, x: 0, y: 6)
                )
        }
    }
}

// MARK: - View Extensions

extension View {
    /// Liquid Glass for navigation/control elements (tab bars, toolbars, FABs).
    /// iOS 26+: uses native glassEffect. Earlier: uses ultraThinMaterial.
    func liquidGlass(cornerRadius: CGFloat = 20) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius))
    }

    /// Standard material card for content (lists, cards). NOT Liquid Glass.
    func liquidGlassCard() -> some View {
        modifier(LiquidGlassCardModifier())
    }

    /// Interactive glass for floating buttons and controls.
    func interactiveGlass(cornerRadius: CGFloat = 30) -> some View {
        modifier(InteractiveGlassModifier(cornerRadius: cornerRadius))
    }
}
