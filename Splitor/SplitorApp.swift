//
//  SplitorApp.swift
//  Splitor
//
//  Main app entry point with SwiftData configuration
//

import SwiftUI
import SwiftData

@main
struct SplitorApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var undoManager = SplitorUndoManager()

    // Persistent flags
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // Local presentation state (decoupled from persistence to avoid loops)
    @State private var showingSplash = false
    @State private var showingOnboarding = false
    @State private var initialized = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Participant.self,
            Expense.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ZStack {
                // Main content
                ContentView()
                    .environmentObject(appState)
                    .environmentObject(undoManager)
                    .modelContainer(sharedModelContainer)
                    .preferredColorScheme(appState.theme.colorScheme)

                // Splash overlay — show on every launch
                if showingSplash {
                    EnhancedSplashScreenView(isPresented: $showingSplash)
                        .environmentObject(appState)
                        .transition(.opacity)
                        .onChange(of: showingSplash) { _, isVisible in
                            // When splash dismisses (isVisible becomes false)
                            if !isVisible {
                                // Mark first launch complete if needed
                                if !hasLaunchedBefore {
                                    hasLaunchedBefore = true
                                }
                                // Present onboarding right after splash if not completed
                                if !hasCompletedOnboarding {
                                    // Ensure it presents after splash fully disappears
                                    DispatchQueue.main.async {
                                        withAnimation {
                                            showingOnboarding = true
                                        }
                                    }
                                }
                            }
                        }
                        .onDisappear {
                            // Extra safety: if splash disappears by any means, ensure onboarding shows on first launch
                            if !hasLaunchedBefore {
                                hasLaunchedBefore = true
                            }
                            if !hasCompletedOnboarding && !showingOnboarding {
                                DispatchQueue.main.async {
                                    withAnimation {
                                        showingOnboarding = true
                                    }
                                }
                            }
                        }
                        .task {
                            // Failsafe: ensure splash never blocks entry
                            try? await Task.sleep(nanoseconds: 3_000_000_000) // 3.0s
                            if showingSplash {
                                showingSplash = false
                            }
                        }
                }

                // Onboarding overlay — only on first launch, after splash
                if showingOnboarding {
                    OnboardingView(isPresented: $hasCompletedOnboarding)
                        .environmentObject(appState)
                        .transition(.opacity)
                        .onChange(of: hasCompletedOnboarding) { _, completed in
                            if completed {
                                withAnimation {
                                    showingOnboarding = false
                                }
                            }
                        }
                }
            }
            .onAppear {
                // Initialize overlays once per app run
                guard !initialized else { return }
                initialized = true

                // Always show splash on app launch
                showingSplash = true

                // Do not show onboarding immediately; present it after the splash if needed
                showingOnboarding = false
            }
        }
    }
}
