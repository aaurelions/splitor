//
//  EnhancedButtons.swift
//  Splitor
//
//  Beautiful animated button components
//

import SwiftUI

// MARK: - Primary Action Button

struct PrimaryActionButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isEnabled: Bool = true
    var fullWidth: Bool = true

    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            HStack(spacing: EnhancedTheme.Spacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                }
                Text(title)
                    .font(EnhancedTheme.Typography.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, EnhancedTheme.Spacing.md)
            .padding(.horizontal, EnhancedTheme.Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(
                        isEnabled
                            ? EnhancedTheme.primaryGradient
                            : LinearGradient(
                                colors: [Color.gray, Color.gray],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                    )
            )
            .shadow(
                color: isEnabled ? EnhancedTheme.primaryBlue.opacity(0.4) : Color.clear,
                radius: 15,
                y: 8
            )
        }
        .disabled(!isEnabled)
        .pressAnimation()
    }
}

// MARK: - Secondary Button

struct SecondaryButton: View {
    @Environment(\.colorScheme) var colorScheme
    let title: String
    let icon: String?
    let action: () -> Void

    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            HStack(spacing: EnhancedTheme.Spacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(EnhancedTheme.Typography.headline)
            }
            .foregroundColor(Color.dynamicText(colorScheme))
            .padding(.vertical, EnhancedTheme.Spacing.sm)
            .padding(.horizontal, EnhancedTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.sm)
                    .fill(Color.dynamicSubtle(colorScheme))
            )
        }
        .pressAnimation()
    }
}

// MARK: - Danger Button

struct DangerButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.warning()
            action()
        }) {
            HStack(spacing: EnhancedTheme.Spacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(EnhancedTheme.Typography.headline)
            }
            .foregroundColor(.white)
            .padding(.vertical, EnhancedTheme.Spacing.sm)
            .padding(.horizontal, EnhancedTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.sm)
                    .fill(EnhancedTheme.dangerGradient)
            )
            .shadow(color: EnhancedTheme.dangerRed.opacity(0.3), radius: 10, y: 5)
        }
        .pressAnimation()
    }
}

// MARK: - Floating Action Button

struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
            }
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(EnhancedTheme.primaryGradient)
                        .shadow(color: EnhancedTheme.primaryBlue.opacity(0.5), radius: 20, y: 10)
                )
        }
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .rotationEffect(.degrees(isPressed ? 90 : 0))
    }
}

// MARK: - Icon Button

struct IconButton: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let size: CGFloat
    let action: () -> Void

    init(icon: String, size: CGFloat = 44, action: @escaping () -> Void) {
        self.icon = icon
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.selection()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size * 0.5, weight: .medium))
                .foregroundColor(Color.dynamicText(colorScheme))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(Color.dynamicSubtle(colorScheme))
                )
        }
        .pressAnimation()
    }
}
