//
//  EnhancedTheme.swift
//  Splitor
//
//  Enhanced theme system with improved colors and effects
//

import SwiftUI

struct EnhancedTheme {
    // MARK: - Enhanced Color Palette

    // Primary Colors
    static let primaryBlue = Color(hex: "3b82f6")
    static let primaryBlueDark = Color(hex: "2563eb")
    static let primaryBlueLight = Color(hex: "60a5fa")

    static let secondaryPurple = Color(hex: "8b5cf6")
    static let secondaryPurpleDark = Color(hex: "7c3aed")

    // Success
    static let successGreen = Color(hex: "10b981")
    static let successGreenLight = Color(hex: "34d399")

    // Warning
    static let warningOrange = Color(hex: "f59e0b")
    static let warningOrangeLight = Color(hex: "fbbf24")

    // Danger
    static let dangerRed = Color(hex: "ef4444")
    static let dangerRedLight = Color(hex: "f87171")

    // Neutral
    static let neutralGray = Color(hex: "6b7280")
    static let neutralGrayLight = Color(hex: "9ca3af")

    // MARK: - Gradients

    static let primaryGradient = LinearGradient(
        colors: [primaryBlue, secondaryPurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let successGradient = LinearGradient(
        colors: [successGreen, Color(hex: "059669")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let dangerGradient = LinearGradient(
        colors: [dangerRed, Color(hex: "dc2626")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGradient = LinearGradient(
        colors: [Color(hex: "f59e0b"), Color(hex: "ef4444")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let coolGradient = LinearGradient(
        colors: [Color(hex: "06b6d4"), Color(hex: "3b82f6")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Shadows

    static func cardShadow(colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.black.opacity(0.3)
            : Color.black.opacity(0.08)
    }

    static func buttonShadow(color: Color) -> Color {
        color.opacity(0.4)
    }

    // MARK: - Spacing

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius

    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let pill: CGFloat = 999
    }

    // MARK: - Typography

    enum Typography {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .bold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold)
        static let body = Font.system(size: 17, weight: .regular)
        static let callout = Font.system(size: 16, weight: .regular)
        static let subheadline = Font.system(size: 15, weight: .regular)
        static let footnote = Font.system(size: 13, weight: .regular)
        static let caption = Font.system(size: 12, weight: .regular)
    }

    // MARK: - Animation Durations

    enum Duration {
        static let instant: Double = 0.1
        static let fast: Double = 0.2
        static let normal: Double = 0.3
        static let slow: Double = 0.5
    }
}

// MARK: - View Extensions

extension View {
    func cardStyle(_ colorScheme: ColorScheme) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                    .fill(Color.dynamicCard(colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                            .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
                    )
                    .shadow(
                        color: EnhancedTheme.cardShadow(colorScheme: colorScheme),
                        radius: 20,
                        x: 0,
                        y: 10
                    )
            )
    }

    func glowEffect(color: Color, radius: CGFloat = 10) -> some View {
        self
            .shadow(color: color.opacity(0.6), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: radius * 2, x: 0, y: 0)
    }

    func pressAnimation() -> some View {
        self.buttonStyle(PressAnimationStyle())
    }
}

struct PressAnimationStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
