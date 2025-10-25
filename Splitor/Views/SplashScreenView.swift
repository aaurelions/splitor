//
//  SplashScreenView.swift
//  Splitor
//
//  Animated splash screen
//

import SwiftUI

struct SplashScreenView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var appState: AppState
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Background with gradient
            LinearGradient(
                colors: [
                    Color(hex: "3b82f6").opacity(0.3),
                    Color(hex: "ef4444").opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .background(Theme.darkBackground)

            VStack(spacing: 20) {
                // Animated logo
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Theme.primaryBlue, Theme.primaryBlue.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: Theme.primaryBlue.opacity(0.5), radius: 30)

                    Text("💸")
                        .font(.system(size: 60))
                        .rotationEffect(.degrees(rotation))
                }
                .scaleEffect(scale)
                .opacity(opacity)

                // App name
                Text("Splitor")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(opacity)

                Text("Split bills easily")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .opacity(opacity)
            }
        }
        .onAppear {
            // Animate entrance
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }

            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }

            // Dismiss after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    opacity = 0
                    scale = 1.2
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isPresented = true
                }
            }
        }
    }
}
