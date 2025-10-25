//
//  AdvancedTheme.swift
//  Splitor
//
//  Advanced theming with mesh gradients and sophisticated effects
//

import SwiftUI

struct AdvancedTheme {

    // MARK: - Mesh Gradients (iOS 18+) / Advanced Gradients

    static let heroGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "667eea"), location: 0.0),
            .init(color: Color(hex: "764ba2"), location: 0.5),
            .init(color: Color(hex: "f093fb"), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let sunsetGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "ff6b6b"), location: 0.0),
            .init(color: Color(hex: "feca57"), location: 0.5),
            .init(color: Color(hex: "ee5a6f"), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let oceanGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "667eea"), location: 0.0),
            .init(color: Color(hex: "06b6d4"), location: 0.5),
            .init(color: Color(hex: "3b82f6"), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let forestGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "11998e"), location: 0.0),
            .init(color: Color(hex: "38ef7d"), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let twilightGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "2c3e50"), location: 0.0),
            .init(color: Color(hex: "3498db"), location: 0.5),
            .init(color: Color(hex: "2c3e50"), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Animated Gradient Background

    static func animatedBackground(colorScheme: ColorScheme) -> some View {
        GeometryReader { geometry in
            ZStack {
                Color.dynamicBackground(colorScheme)
                    .ignoresSafeArea()

                // Floating orbs
                MovingOrb(
                    color: EnhancedTheme.primaryBlue.opacity(colorScheme == .dark ? 0.2 : 0.1),
                    size: 350,
                    x: geometry.size.width * 0.2,
                    y: geometry.size.height * 0.15
                )

                MovingOrb(
                    color: EnhancedTheme.secondaryPurple.opacity(colorScheme == .dark ? 0.2 : 0.1),
                    size: 300,
                    x: geometry.size.width * 0.8,
                    y: geometry.size.height * 0.7
                )

                MovingOrb(
                    color: Color(hex: "ec4899").opacity(colorScheme == .dark ? 0.15 : 0.08),
                    size: 250,
                    x: geometry.size.width * 0.5,
                    y: geometry.size.height * 0.5
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Neumorphic Effects

    static func neumorphicShadow(colorScheme: ColorScheme, isPressed: Bool = false) -> some View {
        Group {
            if colorScheme == .dark {
                Color.clear
                    .shadow(color: Color.white.opacity(isPressed ? 0.03 : 0.05), radius: isPressed ? 2 : 5, x: -3, y: -3)
                    .shadow(color: Color.black.opacity(isPressed ? 0.2 : 0.3), radius: isPressed ? 2 : 5, x: 3, y: 3)
            } else {
                Color.clear
                    .shadow(color: Color.white.opacity(0.7), radius: isPressed ? 2 : 5, x: -3, y: -3)
                    .shadow(color: Color.black.opacity(isPressed ? 0.2 : 0.15), radius: isPressed ? 2 : 5, x: 3, y: 3)
            }
        }
    }

    // MARK: - Glass Effects

    static func ultraThinMaterial(_ colorScheme: ColorScheme) -> some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(
                LinearGradient(
                    colors: [
                        Color.white.opacity(colorScheme == .dark ? 0.05 : 0.3),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}

// MARK: - Moving Orb Component

struct MovingOrb: View {
    let color: Color
    let size: CGFloat
    let x: CGFloat
    let y: CGFloat

    @State private var offset: CGSize = .zero

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color, color.opacity(0.3), Color.clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .blur(radius: 40)
            .offset(x: x + offset.width, y: y + offset.height)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: Double.random(in: 8...12))
                    .repeatForever(autoreverses: true)
                ) {
                    offset = CGSize(
                        width: CGFloat.random(in: -30...30),
                        height: CGFloat.random(in: -30...30)
                    )
                }
            }
    }
}

// MARK: - Advanced View Modifiers

extension View {
    func glassEffect(_ colorScheme: ColorScheme) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(colorScheme == .dark ? 0.08 : 0.4),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(colorScheme == .dark ? 0.2 : 0.6),
                                        Color.white.opacity(colorScheme == .dark ? 0.05 : 0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
    }

    func shimmerEffect() -> some View {
        self.modifier(ShimmerModifier())
    }

    func floatingAnimation(delay: Double = 0) -> some View {
        self.modifier(FloatingModifier(delay: delay))
    }

    func scaleButtonStyle() -> some View {
        self.buttonStyle(ScaleButtonStyleModifier())
    }
}

// MARK: - Shimmer Modifier

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.3),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: -geometry.size.width + (geometry.size.width * 2 * phase))
                    .onAppear {
                        withAnimation(
                            .linear(duration: 1.5)
                            .repeatForever(autoreverses: false)
                        ) {
                            phase = 1
                        }
                    }
                }
            )
            .mask(content)
    }
}

// MARK: - Floating Modifier

struct FloatingModifier: ViewModifier {
    let delay: Double
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    offset = -10
                }
            }
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyleModifier: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .brightness(configuration.isPressed ? -0.1 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
