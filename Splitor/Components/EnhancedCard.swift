//
//  EnhancedCard.swift
//  Splitor
//
//  Enhanced glassmorphic card with depth and animations
//

import SwiftUI

struct EnhancedCard<Content: View>: View {
    @Environment(\.colorScheme) var colorScheme
    let content: Content
    var cornerRadius: CGFloat = EnhancedTheme.CornerRadius.lg
    var padding: CGFloat = EnhancedTheme.Spacing.lg
    var useGradientBorder: Bool = false

    init(
        cornerRadius: CGFloat = EnhancedTheme.CornerRadius.lg,
        padding: CGFloat = EnhancedTheme.Spacing.lg,
        useGradientBorder: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.useGradientBorder = useGradientBorder
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(cardBackground)
    }

    @ViewBuilder
    private var cardBackground: some View {
        ZStack {
            // Main card background with blur
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.dynamicCard(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.05 : 0.3),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            // Border
            if useGradientBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                EnhancedTheme.primaryBlue.opacity(0.5),
                                EnhancedTheme.secondaryPurple.opacity(0.5)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            } else {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
            }
        }
        .shadow(
            color: EnhancedTheme.cardShadow(colorScheme: colorScheme),
            radius: 20,
            x: 0,
            y: 10
        )
        .shadow(
            color: EnhancedTheme.cardShadow(colorScheme: colorScheme).opacity(0.5),
            radius: 40,
            x: 0,
            y: 20
        )
    }
}

// MARK: - Animated Card

struct AnimatedCard<Content: View>: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var isVisible = false
    let content: Content
    let delay: Double

    init(delay: Double = 0, @ViewBuilder content: () -> Content) {
        self.delay = delay
        self.content = content()
    }

    var body: some View {
        EnhancedCard {
            content
        }
        .scaleEffect(isVisible ? 1 : 0.8)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay)) {
                isVisible = true
            }
        }
    }
}

// MARK: - Interactive Card (for tappable cards)

struct InteractiveCard<Content: View>: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var isPressed = false
    let content: Content
    let action: () -> Void

    init(action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }

    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            EnhancedCard {
                content
            }
        }
        .buttonStyle(CardButtonStyle())
    }
}

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
