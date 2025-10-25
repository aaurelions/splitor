//
//  EnhancedSplashScreenView.swift
//  Splitor
//
//  Enhanced splash screen with particle effects and animations
//

import SwiftUI

struct EnhancedSplashScreenView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var appState: AppState

    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    @State private var particles: [Particle] = []
    @State private var showText = false
    @State private var pulseAmount: CGFloat = 1.0
    @State private var containerSize: CGSize = .zero
    @State private var didScheduleDismiss = false

    var body: some View {
        ZStack {
            // Animated background
            animatedBackground

            // Particles
            ForEach(particles) { particle in
                ParticleView(particle: particle)
            }

            // Main content
            VStack(spacing: EnhancedTheme.Spacing.lg) {
                // Logo with glow effect
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    EnhancedTheme.primaryBlue.opacity(0.6),
                                    EnhancedTheme.secondaryPurple.opacity(0.4),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                        .scaleEffect(pulseAmount)
                        .blur(radius: 20)

                    // Main circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    EnhancedTheme.primaryBlue,
                                    EnhancedTheme.secondaryPurple
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 3)
                                .padding(8)
                        )
                        .shadow(color: EnhancedTheme.primaryBlue.opacity(0.6), radius: 30)

                    // AppLogo image (required)
                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                        .rotationEffect(.degrees(rotation))
                        .scaleEffect(1.2)
                        .accessibilityLabel("App Logo")
                }
                .scaleEffect(scale)
                .opacity(opacity)

                // App name with gradient
                if showText {
                    VStack(spacing: EnhancedTheme.Spacing.sm) {
                        Text("Splitor")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 10, y: 5)

                        Text("Split bills easily")
                            .font(EnhancedTheme.Typography.callout)
                            .foregroundColor(.white.opacity(0.9))
                            .tracking(2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear {
                        containerSize = geo.size
                        if particles.isEmpty {
                            startAnimation(in: geo.size)
                        }
                    }
            }
        )
        .onAppear {
            if !containerSize.equalTo(.zero), particles.isEmpty {
                startAnimation(in: containerSize)
            }
        }
    }

    private var animatedBackground: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(hex: "1e3a8a"),
                    Color(hex: "7c3aed"),
                    Color(hex: "be123c")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Animated circles
            GeometryReader { geometry in
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(0.1),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 400, height: 400)
                        .offset(
                            x: geometry.size.width * (index == 0 ? 0.2 : index == 1 ? 0.8 : 0.5),
                            y: geometry.size.height * (index == 0 ? 0.3 : index == 1 ? 0.7 : 0.5)
                        )
                        .blur(radius: 50)
                }
            }
        }
    }

    private func startAnimation(in size: CGSize) {
        // Create particles
        for i in 0..<20 {
            particles.append(Particle(
                delay: Double(i) * 0.1,
                duration: Double.random(in: 2.0...4.0),
                containerSize: size
            ))
        }

        // Pulse animation (kept for subtle feel)
        withAnimation(
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: true)
        ) {
            pulseAmount = 1.25
        }

        // Main entrance animation
        withAnimation(.spring(response: 1.2, dampingFraction: 0.6)) {
            scale = 1.0
            opacity = 1.0
        }

        // Rotation animation
        withAnimation(
            .linear(duration: 3.0)
            .repeatForever(autoreverses: false)
        ) {
            rotation = 360
        }

        // Text appearance
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showText = true
            }
        }

        // Dismiss (guard to schedule once)
        guard !didScheduleDismiss else { return }
        didScheduleDismiss = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeOut(duration: 0.8)) {
                opacity = 0
                scale = 1.2
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                isPresented = false
            }
        }
    }
}

// MARK: - Particle System

struct Particle: Identifiable {
    let id = UUID()
    let delay: Double
    let duration: Double
    let size: CGFloat
    let startX: CGFloat
    let startY: CGFloat
    let endY: CGFloat
    let angle: Double

    init(delay: Double, duration: Double, containerSize: CGSize) {
        self.delay = delay
        self.duration = duration
        self.size = CGFloat.random(in: 3...8)
        self.startX = CGFloat.random(in: -50...(containerSize.width + 50))
        self.startY = containerSize.height + 50
        self.endY = CGFloat.random(in: -100...0)
        self.angle = Double.random(in: 0...360)
    }
}

struct ParticleView: View {
    let particle: Particle
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [.white, .white.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: particle.size, height: particle.size)
            .blur(radius: 1)
            .opacity(opacity)
            .position(
                x: particle.startX + offset * 0.3,
                y: particle.startY - offset
            )
            .rotationEffect(.degrees(particle.angle + Double(offset) * 2.0))
            .onAppear {
                withAnimation(
                    .linear(duration: particle.duration)
                    .delay(particle.delay)
                ) {
                    offset = particle.startY - particle.endY
                    opacity = 0.8
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + particle.delay + particle.duration * 0.7) {
                    withAnimation(.linear(duration: particle.duration * 0.3)) {
                        opacity = 0
                    }
                }
            }
    }
}
