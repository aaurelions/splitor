//
//  TooltipView.swift
//  Splitor
//
//  Contextual tooltips for better user guidance
//

import SwiftUI

struct TooltipView: View {
    @Environment(\.colorScheme) var colorScheme
    let text: String
    let icon: String?
    var position: TooltipPosition = .top

    enum TooltipPosition {
        case top, bottom, leading, trailing
    }

    var body: some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.caption)
            }

            Text(text)
                .font(.caption)
                .lineLimit(2)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.85))
                .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
        )
    }
}

// MARK: - Tooltip Modifier

struct TooltipModifier: ViewModifier {
    @Binding var isShowing: Bool
    let text: String
    let icon: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if isShowing {
                    TooltipView(text: text, icon: icon)
                        .offset(y: -50)
                        .transition(.scale.combined(with: .opacity))
                        .zIndex(1)
                }
            }
    }
}

extension View {
    func tooltip(isShowing: Binding<Bool>, text: String, icon: String? = nil) -> some View {
        self.modifier(TooltipModifier(isShowing: isShowing, text: text, icon: icon))
    }
}

// MARK: - Contextual Help Badge

struct HelpBadge: View {
    @State private var showTooltip = false
    let helpText: String

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                showTooltip.toggle()
            }

            if showTooltip {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation {
                        showTooltip = false
                    }
                }
            }

            HapticFeedback.light()
        } label: {
            Image(systemName: "questionmark.circle.fill")
                .font(.caption)
                .foregroundStyle(
                    LinearGradient(
                        colors: [EnhancedTheme.primaryBlue, EnhancedTheme.secondaryPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .tooltip(isShowing: $showTooltip, text: helpText, icon: "lightbulb.fill")
    }
}

// MARK: - Onboarding Hint

struct OnboardingHint: View {
    @Environment(\.colorScheme) var colorScheme
    @Binding var isShowing: Bool
    let text: String
    let actionText: String
    let action: () -> Void

    var body: some View {
        if isShowing {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)

                    Text(text)
                        .font(.callout)
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Spacer()

                    Button {
                        withAnimation {
                            isShowing = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }
                }

                Button(action: action) {
                    Text(actionText)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(EnhancedTheme.primaryGradient)
                        )
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(EnhancedTheme.warningOrange.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                            .stroke(EnhancedTheme.warningOrange.opacity(0.3), lineWidth: 1)
                    )
            )
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}
