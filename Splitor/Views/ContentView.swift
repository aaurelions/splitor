//
//  ContentView.swift
//  Splitor
//
//  Main view with tab navigation
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState
    @Query(sort: \Participant.createdAt) private var participants: [Participant]
    @Query(sort: \Expense.createdAt, order: .reverse) private var expenses: [Expense]

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Home/Dashboard Tab
            EnhancedHomeView(participants: participants, expenses: expenses)
                .tabItem {
                    Label(Localizable.string(.homeTab, language: appState.language), systemImage: "house.fill")
                }
                .tag(0)

            // Expenses Tab
            EnhancedExpensesView(participants: participants, expenses: expenses)
                .tabItem {
                    Label(Localizable.string(.expensesTab, language: appState.language), systemImage: "dollarsign.circle.fill")
                }
                .tag(1)

            // Results Tab
            EnhancedResultsView(participants: participants, expenses: expenses)
                .tabItem {
                    Label(Localizable.string(.resultsTab, language: appState.language), systemImage: "chart.bar.fill")
                }
                .tag(2)

            // Statistics Tab
            UltraStatisticsView(participants: participants, expenses: expenses)
                .tabItem {
                    Label(Localizable.string(.statsTab, language: appState.language), systemImage: "chart.pie.fill")
                }
                .tag(3)

            // Settings Tab
            UltraSettingsView(participants: participants, expenses: expenses)
                .tabItem {
                    Label(Localizable.string(.settingsTab, language: appState.language), systemImage: "gear")
                }
                .tag(4)
        }
        .onAppear {
            setupTabBarAppearance()
            seedDataIfNeeded()
        }
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(colorScheme == .dark ? Theme.darkCardBackground : Theme.lightCardBackground)

        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    private func seedDataIfNeeded() {
        // Seed only on first run if you want sample content
        // Intentionally unchanged
    }
}
