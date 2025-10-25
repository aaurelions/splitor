//
//  EmptyStateView.swift
//  Splitor
//
//  Beautiful empty state components
//

import SwiftUI

struct EmptyStateView: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let title: String
    let description: String
    var actionTitle: String?
    var action: (() -> Void)?

    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: EnhancedTheme.Spacing.lg) {
            // Animated icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                EnhancedTheme.primaryBlue.opacity(0.1),
                                EnhancedTheme.secondaryPurple.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                    .opacity(isAnimating ? 0.5 : 1.0)

                Image(systemName: icon)
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(EnhancedTheme.primaryBlue)
                    .rotationEffect(.degrees(isAnimating ? 5 : -5))
            }
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true)
                ) {
                    isAnimating = true
                }
            }

            VStack(spacing: EnhancedTheme.Spacing.sm) {
                Text(title)
                    .font(EnhancedTheme.Typography.title2)
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(description)
                    .font(EnhancedTheme.Typography.callout)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, EnhancedTheme.Spacing.xl)
            }

            if let actionTitle = actionTitle, let action = action {
                SecondaryButton(title: actionTitle, icon: "plus.circle.fill", action: action)
                    .padding(.top, EnhancedTheme.Spacing.sm)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EnhancedTheme.Spacing.xxl)
    }
}

// MARK: - Skeleton Loading View

struct SkeletonLoadingView: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: EnhancedTheme.Spacing.md) {
            ForEach(0..<5, id: \.self) { _ in
                HStack(spacing: EnhancedTheme.Spacing.md) {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 50)

                    VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.sm) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                            .frame(height: 16)
                            .frame(maxWidth: .infinity)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 12)
                            .frame(maxWidth: 150)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                        .fill(Color.gray.opacity(0.1))
                )
            }
        }
        .opacity(isAnimating ? 0.5 : 1.0)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.0)
                .repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Success Animation View

struct SuccessAnimationView: View {
    @State private var scale: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .fill(EnhancedTheme.successGradient)
                .frame(width: 100, height: 100)
                .scaleEffect(scale)
                .opacity(opacity)

            Image(systemName: "checkmark")
                .font(.system(size: 50, weight: .bold))
                .foregroundColor(.white)
                .rotationEffect(.degrees(rotation))
                .scaleEffect(scale)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1)) {
                rotation = 360
            }
        }
    }
}
