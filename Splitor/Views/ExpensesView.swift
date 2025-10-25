//
//  ExpensesView.swift
//  Splitor
//
//  View displaying all expenses with delete and detail view
//

import SwiftUI
import SwiftData

struct ExpensesView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var selectedExpense: Expense?
    @State private var showingExpenseDetail = false
    @State private var expenseToDelete: Expense?
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if expenses.isEmpty {
                        emptyStateView
                    } else {
                        ForEach(expenses) { expense in
                            ExpenseRowView(expense: expense, currencyCode: appState.currency.code)
                                .onTapGesture {
                                    selectedExpense = expense
                                    showingExpenseDetail = true
                                    HapticFeedback.light()
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        expenseToDelete = expense
                                        showingDeleteAlert = true
                                    } label: {
                                        Label(Localizable.string(.deleteBtn, language: appState.language), systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
                .padding()
            }
            .background(backgroundGradient)
            .navigationTitle(Localizable.string(.expenseLogTitle, language: appState.language))
            .sheet(isPresented: $showingExpenseDetail) {
                if let expense = selectedExpense {
                    ExpenseDetailView(expense: expense)
                }
            }
            .alert(Localizable.string(.areYouSure, language: appState.language), isPresented: $showingDeleteAlert, presenting: expenseToDelete) { expense in
                Button(Localizable.string(.cancelBtn, language: appState.language), role: .cancel) {
                    expenseToDelete = nil
                }
                Button(Localizable.string(.deleteBtn, language: appState.language), role: .destructive) {
                    deleteExpense(expense)
                }
            } message: { _ in
                Text(Localizable.string(.confirmRemoveExpense, language: appState.language))
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "receipt")
                .font(.system(size: 60))
                .foregroundColor(Color.dynamicTextMuted(colorScheme))

            Text(Localizable.string(.noExpenses, language: appState.language))
                .font(.headline)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private var backgroundGradient: some View {
        Color.dynamicBackground(colorScheme)
            .ignoresSafeArea()
    }

    private func deleteExpense(_ expense: Expense) {
        modelContext.delete(expense)
        try? modelContext.save()
        HapticFeedback.success()
    }
}

struct ExpenseRowView: View {
    @Environment(\.colorScheme) var colorScheme
    let expense: Expense
    let currencyCode: String

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                // Category Icon
                Text(expense.category.rawValue)
                    .font(.system(size: 32))
                    .frame(width: 50, height: 50)
                    .background(Color.dynamicSubtle(colorScheme))
                    .cornerRadius(12)

                // Expense Details
                VStack(alignment: .leading, spacing: 6) {
                    Text(expense.expenseDescription)
                        .font(.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(2)
                        .layoutPriority(1)

                    if let paidBy = expense.paidByParticipant {
                        HStack(spacing: 4) {
                            Text("Paid by")
                                .font(.caption)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                            Text(paidBy.name)
                                .font(.caption.bold())
                                .foregroundColor(Theme.primaryBlue)
                                .lineLimit(1)
                        }
                    }

                    if let sharedWith = expense.sharedWithParticipants, !sharedWith.isEmpty {
                        Text("Shared with: \(sharedWith.count) people")
                            .font(.caption)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                            .lineLimit(1)
                    }
                }

                Spacer()

                // Amount
                VStack(alignment: .trailing, spacing: 4) {
                    Text(expense.amount, format: .currency(code: currencyCode))
                        .font(.title3.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Text(expense.createdAt, style: .date)
                        .font(.caption2)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }
            }
        }
    }
}

