//
//  QuickActionButton.swift
//  Splitor
//
//  Quick action buttons for common tasks
//

import SwiftUI

struct QuickActionButton: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let title: String
    let subtitle: String?
    let color: Color
    let action: () -> Void

    init(
        icon: String,
        title: String,
        subtitle: String? = nil,
        color: Color = EnhancedTheme.primaryBlue,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)

                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .shadow(color: color.opacity(0.4), radius: 10, y: 5)

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(Color.dynamicCard(colorScheme))
                    .shadow(
                        color: EnhancedTheme.cardShadow(colorScheme: colorScheme),
                        radius: 10,
                        y: 5
                    )
            )
        }
        .scaleButtonStyle()
    }
}

// MARK: - Quick Action Grid

struct QuickActionGrid: View {
    let actions: [QuickAction]

    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            ForEach(actions) { action in
                QuickActionCard(action: action)
            }
        }
    }
}

struct QuickActionCard: View {
    @Environment(\.colorScheme) var colorScheme
    let action: QuickAction

    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action.handler()
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(action.color.opacity(0.1))
                        .frame(width: 60, height: 60)

                    Image(systemName: action.icon)
                        .font(.title2)
                        .foregroundColor(action.color)
                }

                VStack(spacing: 4) {
                    Text(action.title)
                        .font(.caption.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))

                    if let count = action.count {
                        Text("\(count)")
                            .font(.caption2)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(Color.dynamicCard(colorScheme))
                    .shadow(
                        color: EnhancedTheme.cardShadow(colorScheme: colorScheme),
                        radius: 8,
                        y: 4
                    )
            )
        }
        .scaleButtonStyle()
    }
}

struct QuickAction: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let count: Int?
    let color: Color
    let handler: () -> Void
}
