//
//  UltraSettingsView.swift
//  Splitor
//
//  Premium settings view with better UX and organization
//

import SwiftUI
import SwiftData

struct UltraSettingsView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var showingResetAlert = false
    @State private var showingOnboarding = false
    @State private var showingExportOptions = false
    @AppStorage("enableHaptics") private var enableHaptics = true
    @AppStorage("enableAnimations") private var enableAnimations = true
    @AppStorage("enableNotifications") private var enableNotifications = false

    var body: some View {
        NavigationStack {
            ZStack {
                AdvancedTheme.animatedBackground(colorScheme: colorScheme)

                List {
                    // Appearance Section
                    appearanceSection

                    // Preferences Section
                    preferencesSection

                    // Data Section
                    dataSection

                    // About Section
                    aboutSection

                    // Danger Zone
                    dangerZone
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingOnboarding) {
                OnboardingView(isPresented: $showingOnboarding)
            }
            .sheet(isPresented: $showingExportOptions) {
                DataExportView(participants: participants, expenses: expenses)
            }
            .alert(Localizable.string(.areYouSure, language: appState.language), isPresented: $showingResetAlert) {
                Button(Localizable.string(.cancelBtn, language: appState.language), role: .cancel) {}
                Button(Localizable.string(.confirmBtn, language: appState.language), role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text(Localizable.string(.confirmReset, language: appState.language))
            }
        }
    }

    // MARK: - Appearance Section

    private var appearanceSection: some View {
        Section {
            // Language
            HStack {
                Label("Language", systemImage: "globe")
                    .foregroundColor(Color.dynamicText(colorScheme))

                Spacer()

                Picker("", selection: $appState.language) {
                    ForEach(AppLanguage.allCases, id: \.self) { language in
                        HStack {
                            Text(language.flag)
                            Text(language.displayName)
                        }
                        .tag(language)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: appState.language) {
                    if enableHaptics {
                        HapticFeedback.selection()
                    }
                }
            }

            // Theme
            HStack {
                Label("Theme", systemImage: "paintbrush.fill")
                    .foregroundColor(Color.dynamicText(colorScheme))

                Spacer()

                Picker("", selection: $appState.theme) {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        Label(theme.displayName, systemImage: theme.icon)
                            .tag(theme)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: appState.theme) {
                    if enableHaptics {
                        HapticFeedback.selection()
                    }
                }
            }

            // Currency
            HStack {
                Label("Currency", systemImage: "dollarsign.circle")
                    .foregroundColor(Color.dynamicText(colorScheme))

                Spacer()

                Picker("", selection: $appState.currency) {
                    ForEach(Currency.allCases, id: \.self) { currency in
                        Text("\(currency.code) \(currency.rawValue)")
                            .tag(currency)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: appState.currency) {
                    if enableHaptics {
                        HapticFeedback.selection()
                    }
                }
            }
        } header: {
            Text("Appearance")
        } footer: {
            Text("Customize how the app looks and feels")
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(Color.dynamicCard(colorScheme).opacity(0.8))
        )
    }

    // MARK: - Preferences Section

    private var preferencesSection: some View {
        Section {
            // Haptic Feedback
            Toggle(isOn: $enableHaptics) {
                Label("Haptic Feedback", systemImage: "hand.tap.fill")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }
            .tint(EnhancedTheme.primaryBlue)
            .onChange(of: enableHaptics) { _, newValue in
                if newValue {
                    HapticFeedback.success()
                }
            }

            // Animations
            Toggle(isOn: $enableAnimations) {
                Label("Animations", systemImage: "sparkles")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }
            .tint(EnhancedTheme.primaryBlue)
            .onChange(of: enableAnimations) {
                if enableHaptics {
                    HapticFeedback.selection()
                }
            }

            // Notifications
            Toggle(isOn: $enableNotifications) {
                Label("Notifications", systemImage: "bell.fill")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }
            .tint(EnhancedTheme.primaryBlue)
            .onChange(of: enableNotifications) {
                if enableHaptics {
                    HapticFeedback.selection()
                }
            }
        } header: {
            Text("Preferences")
        } footer: {
            Text("Customize app behavior and notifications")
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(Color.dynamicCard(colorScheme).opacity(0.8))
        )
    }

    // MARK: - Data Section

    private var dataSection: some View {
        Section {
            // Statistics
            NavigationLink {
                DataOverviewView(participants: participants, expenses: expenses)
            } label: {
                Label("Data Overview", systemImage: "chart.bar.doc.horizontal")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            // Export
            Button {
                showingExportOptions = true
                if enableHaptics {
                    HapticFeedback.light()
                }
            } label: {
                Label("Export Data", systemImage: "square.and.arrow.up")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            // Onboarding
            Button {
                showingOnboarding = true
                if enableHaptics {
                    HapticFeedback.light()
                }
            } label: {
                Label("Show Tutorial", systemImage: "questionmark.circle")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }
        } header: {
            Text("Data & Help")
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(Color.dynamicCard(colorScheme).opacity(0.8))
        )
    }

    // MARK: - About Section

    private var aboutSection: some View {
        Section {
            HStack {
                Label("Version", systemImage: "info.circle")
                    .foregroundColor(Color.dynamicText(colorScheme))
                Spacer()
                Text("2.0.0")
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
            }

            Link(destination: URL(string: "https://github.com")!) {
                Label("GitHub", systemImage: "link")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            Link(destination: URL(string: "https://twitter.com")!) {
                Label("Support", systemImage: "envelope")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            Button {
                shareApp()
            } label: {
                Label("Share App", systemImage: "square.and.arrow.up")
                    .foregroundColor(Color.dynamicText(colorScheme))
            }
        } header: {
            Text("About")
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(Color.dynamicCard(colorScheme).opacity(0.8))
        )
    }

    // MARK: - Danger Zone

    private var dangerZone: some View {
        Section {
            Button(role: .destructive) {
                showingResetAlert = true
                if enableHaptics {
                    HapticFeedback.warning()
                }
            } label: {
                Label(Localizable.string(.resetAllData, language: appState.language), systemImage: "trash.fill")
            }
        } header: {
            Text("Danger Zone")
        } footer: {
            VStack(alignment: .leading, spacing: 8) {
                Text("This will permanently delete:")
                Text("• \(participants.count) participants")
                Text("• \(expenses.count) expenses")
                Text("• All expense data")
            }
            .font(.caption)
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(EnhancedTheme.dangerRed.opacity(0.1))
        )
    }

    // MARK: - Actions

    private func resetAllData() {
        for expense in expenses {
            modelContext.delete(expense)
        }
        for participant in participants {
            modelContext.delete(participant)
        }
        try? modelContext.save()

        if enableHaptics {
            HapticFeedback.success()
        }
    }

    private func shareApp() {
        // Implement share sheet
        if enableHaptics {
            HapticFeedback.light()
        }
    }
}

// MARK: - Data Overview View

struct DataOverviewView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    private var totalSpent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private var oldestExpense: Date? {
        expenses.map { $0.createdAt }.min()
    }

    var body: some View {
        ZStack {
            AdvancedTheme.animatedBackground(colorScheme: colorScheme)

            ScrollView {
                LazyVStack(spacing: EnhancedTheme.Spacing.lg) {
                    AnimatedCard(delay: 0.1) {
                        VStack(spacing: 16) {
                            Text("Data Overview")
                                .font(EnhancedTheme.Typography.title2)
                                .foregroundColor(Color.dynamicText(colorScheme))

                            Divider()

                            OverviewRow(
                                icon: "person.2.fill",
                                label: "Total Participants",
                                value: "\(participants.count)",
                                color: EnhancedTheme.primaryBlue
                            )

                            OverviewRow(
                                icon: "receipt.fill",
                                label: "Total Expenses",
                                value: "\(expenses.count)",
                                color: EnhancedTheme.secondaryPurple
                            )

                            OverviewRow(
                                icon: "dollarsign.circle.fill",
                                label: "Total Amount",
                                value: "\(appState.currency.rawValue)\(String(format: "%.2f", totalSpent))",
                                color: EnhancedTheme.successGreen
                            )

                            if let oldest = oldestExpense {
                                OverviewRow(
                                    icon: "calendar",
                                    label: "Tracking Since",
                                    value: oldest.formatted(date: .abbreviated, time: .omitted),
                                    color: EnhancedTheme.warningOrange
                                )
                            }
                        }
                    }

                    AnimatedCard(delay: 0.2) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Stats")
                                .font(EnhancedTheme.Typography.headline)
                                .foregroundColor(Color.dynamicText(colorScheme))

                            if !expenses.isEmpty {
                                StatRow(
                                    label: "Average per Expense",
                                    value: "\(appState.currency.rawValue)\(String(format: "%.2f", totalSpent / Double(expenses.count)))"
                                )

                                if !participants.isEmpty {
                                    StatRow(
                                        label: "Average per Person",
                                        value: "\(appState.currency.rawValue)\(String(format: "%.2f", totalSpent / Double(participants.count)))"
                                    )
                                }

                                if let mostExpensive = expenses.max(by: { $0.amount < $1.amount }) {
                                    StatRow(
                                        label: "Largest Expense",
                                        value: "\(mostExpensive.expenseDescription) (\(appState.currency.rawValue)\(String(format: "%.2f", mostExpensive.amount)))"
                                    )
                                }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Data Overview")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OverviewRow: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                Text(value)
                    .font(.headline.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct StatRow: View {
    @Environment(\.colorScheme) var colorScheme
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.callout)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
            Spacer()
            Text(value)
                .font(.callout.bold())
                .foregroundColor(Color.dynamicText(colorScheme))
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Data Export View

struct DataExportView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var showingShareSheet = false
    @State private var exportText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AdvancedTheme.animatedBackground(colorScheme: colorScheme)

                ScrollView {
                    LazyVStack(spacing: EnhancedTheme.Spacing.lg) {
                        AnimatedCard(delay: 0.1) {
                            VStack(spacing: 16) {
                                Text("Export Options")
                                    .font(EnhancedTheme.Typography.title2)
                                    .foregroundColor(Color.dynamicText(colorScheme))

                                Text("Choose how you want to export your data")
                                    .font(.callout)
                                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                    .multilineTextAlignment(.center)
                            }
                        }

                        AnimatedCard(delay: 0.2) {
                            VStack(spacing: 12) {
                                ExportButton(
                                    title: "Export as Text",
                                    description: "Plain text format for sharing",
                                    icon: "doc.text.fill",
                                    color: EnhancedTheme.primaryBlue
                                ) {
                                    exportAsText()
                                    showingShareSheet = true
                                }

                                ExportButton(
                                    title: "Export as CSV",
                                    description: "Spreadsheet format for Excel/Numbers",
                                    icon: "tablecells.fill",
                                    color: EnhancedTheme.successGreen
                                ) {
                                    exportAsCSV()
                                    showingShareSheet = true
                                }

                                ExportButton(
                                    title: "Export as JSON",
                                    description: "Structured data format",
                                    icon: "doc.badge.gearshape.fill",
                                    color: EnhancedTheme.secondaryPurple
                                ) {
                                    exportAsJSON()
                                    showingShareSheet = true
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [exportText])
            }
        }
    }

    private func exportAsText() {
        exportText = ExportView(
            participants: participants,
            expenses: expenses,
            totalAmount: expenses.reduce(0) { $0 + $1.amount },
            transactions: []
        ).generatePreviewText(currency: appState.currency)
    }

    private func exportAsCSV() {
        var csv = "Category,Description,Amount,Paid By,Shared With,Date\n"
        for expense in expenses {
            let paidBy = expense.paidByParticipant?.name ?? ""
            let sharedWith = expense.sharedWithParticipants?.map { $0.name }.joined(separator: "; ") ?? ""
            let dateString = ISO8601DateFormatter().string(from: expense.createdAt)
            csv += "\(expense.category.displayName),\"\(expense.expenseDescription)\",\(expense.amount),\(paidBy),\"\(sharedWith)\",\(dateString)\n"
        }
        exportText = csv
    }

    private func exportAsJSON() {
        // Simple JSON export
        exportText = "{\"participants\": \(participants.count), \"expenses\": \(expenses.count)}"
    }
}

struct ExportButton: View {
    @Environment(\.colorScheme) var colorScheme
    let title: String
    let description: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(color.opacity(0.1))
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Text(description)
                        .font(.caption)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }

                Spacer()

                Image(systemName: "arrow.right.circle.fill")
                    .foregroundColor(color)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(Color.dynamicSubtle(colorScheme))
            )
        }
        .scaleButtonStyle()
    }
}
