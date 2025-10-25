//
//  ResultsView.swift
//  Splitor
//
//  View displaying debt calculations and settlements
//

import SwiftUI

struct ResultsView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var showingExportSheet = false

    private var calculations: (total: Double, transactions: [DebtTransaction]) {
        DebtCalculator.calculateDebts(participants: participants, expenses: expenses)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if participants.count < 2 || expenses.isEmpty {
                        emptyStateView
                    } else {
                        summaryCard

                        if calculations.transactions.isEmpty {
                            settledView
                        } else {
                            transactionsView
                        }
                    }
                }
                .padding()
            }
            .background(backgroundGradient)
            .navigationTitle(Localizable.string(.resultsTitle, language: appState.language))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingExportSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(expenses.isEmpty)
                }
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportView(
                    participants: participants,
                    expenses: expenses,
                    totalAmount: calculations.total,
                    transactions: calculations.transactions
                )
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 60))
                .foregroundColor(Color.dynamicTextMuted(colorScheme))

            Text(Localizable.string(.noResults, language: appState.language))
                .font(.headline)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private var summaryCard: some View {
        GlassCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .font(.title2)
                        .foregroundColor(Theme.primaryBlue)

                    Text("Summary")
                        .font(.title2.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Spacer()
                }

                Divider()

                HStack {
                    Text(Localizable.string(.totalExpenses, language: appState.language))
                        .font(.headline)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))

                    Spacer()

                    Text(calculations.total, format: .currency(code: appState.currency.code))
                        .font(.title.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.dynamicSubtle(colorScheme))
                .cornerRadius(8)
            }
        }
    }

    private var settledView: some View {
        GlassCard {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Theme.successGreen)

                Text(Localizable.string(.allSettled, language: appState.language))
                    .font(.title2.bold())
                    .foregroundColor(Theme.successGreen)

                Text("Everyone has paid their fair share!")
                    .font(.subheadline)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
    }

    private var transactionsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(Localizable.string(.whoOwesWhom, language: appState.language))
                .font(.title2.bold())
                .foregroundColor(Color.dynamicText(colorScheme))
                .padding(.horizontal, 4)

            ForEach(calculations.transactions) { transaction in
                TransactionRowView(transaction: transaction, currencyCode: appState.currency.code)
            }
        }
    }

    private var backgroundGradient: some View {
        Color.dynamicBackground(colorScheme)
            .ignoresSafeArea()
    }
}

struct TransactionRowView: View {
    @Environment(\.colorScheme) var colorScheme
    let transaction: DebtTransaction
    let currencyCode: String

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                // From Person
                VStack(spacing: 4) {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Theme.dangerRed, Theme.dangerRed.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text(String(transaction.from.prefix(1)))
                                .font(.headline.bold())
                                .foregroundColor(.white)
                        )

                    Text(transaction.from)
                        .font(.caption.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                }

                // Arrow
                VStack(spacing: 4) {
                    Image(systemName: "arrow.right")
                        .font(.title2)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))

                    Text(transaction.amount, format: .currency(code: currencyCode))
                        .font(.headline.bold())
                        .foregroundColor(Theme.primaryBlue)
                }
                .frame(maxWidth: .infinity)

                // To Person
                VStack(spacing: 4) {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Theme.successGreen, Theme.successGreen.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text(String(transaction.to.prefix(1)))
                                .font(.headline.bold())
                                .foregroundColor(.white)
                        )

                    Text(transaction.to)
                        .font(.caption.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                }
            }
        }
    }
}

