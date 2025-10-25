//
//  OnboardingView.swift
//  Splitor
//
//  Interactive onboarding flow for first-time users
//

import SwiftUI

struct OnboardingView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState
    @Binding var isPresented: Bool

    @State private var currentPage = 0
    @State private var appeared = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "person.2.fill",
            title: "Add Participants",
            description: "Start by adding friends, roommates, or anyone you share expenses with",
            color: Color(hex: "3b82f6"),
            image: "onboarding.participants"
        ),
        OnboardingPage(
            icon: "plus.circle.fill",
            title: "Track Expenses",
            description: "Quickly add expenses with our easy 4-step wizard. Choose categories and split however you want",
            color: Color(hex: "8b5cf6"),
            image: "onboarding.expenses"
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "Smart Analytics",
            description: "See who spent what with beautiful charts and get smart insights about your spending",
            color: Color(hex: "10b981"),
            image: "onboarding.analytics"
        ),
        OnboardingPage(
            icon: "arrow.left.arrow.right",
            title: "Settle Up",
            description: "We calculate the optimal way to settle debts with minimum transactions",
            color: Color(hex: "f59e0b"),
            image: "onboarding.settle"
        ),
        OnboardingPage(
            icon: "checkmark.seal.fill",
            title: "Ready to Split!",
            description: "You're all set! Let's start tracking expenses and settling debts easily",
            color: Color(hex: "ec4899"),
            image: "onboarding.ready"
        )
    ]

    var body: some View {
        ZStack {
            // Background
            AdvancedTheme.animatedBackground(colorScheme: colorScheme)

            VStack(spacing: 0) {
                // Skip button
                if currentPage < pages.count - 1 {
                    HStack {
                        Spacer()
                        Button {
                            withAnimation {
                                isPresented = true // mark onboarding completed
                            }
                            HapticFeedback.light()
                        } label: {
                            Text("Skip")
                                .font(.headline)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                .padding()
                        }
                    }
                }

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        OnboardingPageView(page: page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page indicator and buttons
                VStack(spacing: EnhancedTheme.Spacing.xl) {
                    // Custom page indicator
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? pages[currentPage].color : Color.gray.opacity(0.3))
                                .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                                .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }

                    // Action button
                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                currentPage += 1
                            }
                            HapticFeedback.light()
                        } label: {
                            HStack {
                                Text("Continue")
                                    .font(.headline)
                                Image(systemName: "arrow.right")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                                    .fill(
                                        LinearGradient(
                                            colors: [pages[currentPage].color, pages[currentPage].color.opacity(0.7)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .shadow(color: pages[currentPage].color.opacity(0.4), radius: 15, y: 8)
                        }
                        .scaleButtonStyle()
                    } else {
                        Button {
                            withAnimation {
                                isPresented = true // mark onboarding completed
                            }
                            HapticFeedback.success()
                        } label: {
                            HStack {
                                Text("Get Started")
                                    .font(.headline.bold())
                                Image(systemName: "arrow.right.circle.fill")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                                    .fill(
                                        LinearGradient(
                                            colors: [pages[currentPage].color, pages[currentPage].color.opacity(0.7)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .shadow(color: pages[currentPage].color.opacity(0.5), radius: 20, y: 10)
                            .shimmerEffect()
                        }
                        .scaleButtonStyle()
                    }
                }
                .padding(.horizontal, EnhancedTheme.Spacing.xl)
                .padding(.bottom, EnhancedTheme.Spacing.xl)
            }
        }
        .gesture(
            DragGesture()
                .onEnded { gesture in
                    if gesture.translation.width < -50 && currentPage < pages.count - 1 {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            currentPage += 1
                        }
                        HapticFeedback.selection()
                    } else if gesture.translation.width > 50 && currentPage > 0 {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            currentPage -= 1
                        }
                        HapticFeedback.selection()
                    }
                }
        )
    }
}

// MARK: - Onboarding Page Model

struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
    let color: Color
    let image: String
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    @Environment(\.colorScheme) var colorScheme
    let page: OnboardingPage
    let index: Int

    @State private var appeared = false

    var body: some View {
        VStack(spacing: EnhancedTheme.Spacing.xl) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                page.color.opacity(0.3),
                                page.color.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 20)
                    .scaleEffect(appeared ? 1.2 : 0.8)

                Image(systemName: page.icon)
                    .font(.system(size: 80, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [page.color, page.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(appeared ? 1 : 0.5)
                    .rotationEffect(.degrees(appeared ? 0 : 180))
            }
            .frame(height: 200)

            // Content
            VStack(spacing: EnhancedTheme.Spacing.md) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)

                Text(page.description)
                    .font(.body)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, EnhancedTheme.Spacing.xl)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
            }

            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                appeared = true
            }
        }
        .onChange(of: index) {
            appeared = false
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(isPresented: .constant(true))
            .environmentObject(AppState())
    }
}
#endif
