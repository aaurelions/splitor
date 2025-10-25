//
//  SettingsView.swift
//  Splitor
//
//  Settings view for theme, language, and currency
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var showingResetAlert = false

    var body: some View {
        NavigationStack {
            List {
                // App Settings Section
                Section {
                    // Language Picker
                    HStack {
                        Label(Localizable.string(.languageLabel, language: appState.language), systemImage: "globe")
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
                            HapticFeedback.selection()
                        }
                    }

                    // Theme Picker
                    HStack {
                        Label(Localizable.string(.themeLabel, language: appState.language), systemImage: "paintbrush.fill")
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
                            HapticFeedback.selection()
                        }
                    }

                    // Currency Picker
                    HStack {
                        Label(Localizable.string(.currencyLabel, language: appState.language), systemImage: "dollarsign.circle")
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
                            HapticFeedback.selection()
                        }
                    }
                } header: {
                    Text(Localizable.string(.preferencesHeader, language: appState.language))
                }

                // Statistics Section
                Section {
                    HStack {
                        Label(Localizable.string(.totalParticipants, language: appState.language), systemImage: "person.2.fill")
                            .foregroundColor(Color.dynamicText(colorScheme))
                        Spacer()
                        Text("\(participants.count)")
                            .font(.headline)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }

                    HStack {
                        Label(Localizable.string(.totalExpensesCount, language: appState.language), systemImage: "receipt.fill")
                            .foregroundColor(Color.dynamicText(colorScheme))
                        Spacer()
                        Text("\(expenses.count)")
                            .font(.headline)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }

                    HStack {
                        Label(Localizable.string(.totalAmountLabel, language: appState.language), systemImage: "dollarsign.circle.fill")
                            .foregroundColor(Color.dynamicText(colorScheme))
                        Spacer()
                        Text("\(appState.currency.rawValue)\(String(format: "%.2f", expenses.reduce(0) { $0 + $1.amount }))")
                            .font(.headline)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }
                } header: {
                    Text(Localizable.string(.overviewHeader, language: appState.language))
                }

                // About Section
                Section {
                    HStack {
                        Label(Localizable.string(.versionLabel, language: appState.language), systemImage: "info.circle")
                            .foregroundColor(Color.dynamicText(colorScheme))
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }

                    Link(destination: URL(string: "https://github.com")!) {
                        Label(Localizable.string(.githubLabel, language: appState.language), systemImage: "link")
                            .foregroundColor(Color.dynamicText(colorScheme))
                    }
                } header: {
                    Text(Localizable.string(.aboutHeader, language: appState.language))
                }

                // Danger Zone
                Section {
                    Button(role: .destructive) {
                        showingResetAlert = true
                        HapticFeedback.warning()
                    } label: {
                        Label(Localizable.string(.resetAllData, language: appState.language), systemImage: "trash.fill")
                    }
                } header: {
                    Text(Localizable.string(.dangerZoneHeader, language: appState.language))
                } footer: {
                    Text(Localizable.string(.dangerFooter, language: appState.language))
                        .font(.caption)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(Localizable.string(.settingsTitle, language: appState.language))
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

    private func resetAllData() {
        // Delete all expenses
        for expense in expenses {
            modelContext.delete(expense)
        }

        // Delete all participants
        for participant in participants {
            modelContext.delete(participant)
        }

        try? modelContext.save()
        HapticFeedback.success()
    }
}
