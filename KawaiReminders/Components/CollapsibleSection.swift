//
//  CollapsibleSection.swift
//  KawaiReminders
//
//  Collapsible section with fluid spring animations and VoiceOver support.
//

import SwiftUI
import UIKit

struct CollapsibleSection<Content: View>: View {
    let title: String
    let count: Int
    @Binding var isExpanded: Bool
    let content: Content

    init(title: String, count: Int, isExpanded: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.title = title
        self.count = count
        self._isExpanded = isExpanded
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 10) {
                    Spacer()

                    Text(title.uppercased())
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(red: 0.4, green: 0.25, blue: 0.5))
                        .tracking(1.2)

                    Text("\(count)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.89, green: 0.0, blue: 0.49), Color(red: 0.7, green: 0.0, blue: 0.55)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .accessibilityLabel("\(count) items")

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(red: 0.55, green: 0.4, blue: 0.65))
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isExpanded)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
            .accessibilityLabel("\(title), \(count) items, \(isExpanded ? "expanded" : "collapsed")")
            .accessibilityHint("Double tap to \(isExpanded ? "collapse" : "expand")")
            .accessibilityAddTraits(.isButton)

            if isExpanded {
                VStack(spacing: 10) {
                    content
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: -8)).combined(with: .scale(scale: 0.97, anchor: .top)),
                    removal: .opacity.combined(with: .scale(scale: 0.97, anchor: .top))
                ))
            }
        }
    }
}
