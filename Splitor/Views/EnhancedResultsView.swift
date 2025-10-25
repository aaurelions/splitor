//
//  EnhancedResultsView.swift
//  Splitor
//
//  Enhanced results view with animated transactions
//

import SwiftUI

struct EnhancedResultsView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var showingExportSheet = false
    @State private var animateTransactions = false

    private var calculations: (total: Double, transactions: [DebtTransaction]) {
        DebtCalculator.calculateDebts(participants: participants, expenses: expenses)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.dynamicBackground(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: EnhancedTheme.Spacing.lg) {
                        if participants.count < 2 || expenses.isEmpty {
                            emptyState
                        } else {
                            summaryCard
                            balanceBreakdown
                            if calculations.transactions.isEmpty {
                                settledCard
                            } else {
                                transactionsSection
                            }
                            exportButton
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(Localizable.string(.resultsTitle, language: appState.language))
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                    animateTransactions = true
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

    private var emptyState: some View {
        EmptyStateView(
            icon: "chart.pie",
            title: Localizable.string(.noResults, language: appState.language),
            description: "Add some participants and expenses to see the breakdown"
        )
    }

    private var summaryCard: some View {
        AnimatedCard(delay: 0.1) {
            VStack(spacing: EnhancedTheme.Spacing.lg) {
                HStack {
                    Label("Summary", systemImage: "chart.bar.fill")
                        .font(EnhancedTheme.Typography.title2)
                        .foregroundStyle(EnhancedTheme.primaryGradient)
                    Spacer()
                }

                ZStack {
                    RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                        .fill(
                            LinearGradient(
                                colors: [
                                    EnhancedTheme.primaryBlue.opacity(0.1),
                                    EnhancedTheme.secondaryPurple.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            EnhancedTheme.primaryBlue.opacity(0.3),
                                            EnhancedTheme.secondaryPurple.opacity(0.3)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )

                    VStack(spacing: 8) {
                        Text(Localizable.string(.totalExpenses, language: appState.language))
                            .font(EnhancedTheme.Typography.callout)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))

                        Text(calculations.total, format: .currency(code: appState.currency.code))
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(EnhancedTheme.primaryGradient)
                    }
                    .padding(.vertical, EnhancedTheme.Spacing.lg)
                }

                HStack(spacing: EnhancedTheme.Spacing.md) {
                    miniStatView(icon: "person.2.fill", value: "\(participants.count)", label: "People")
                    Divider()
                    miniStatView(icon: "receipt.fill", value: "\(expenses.count)", label: "Expenses")
                    Divider()
                    miniStatView(icon: "arrow.left.arrow.right", value: "\(calculations.transactions.count)", label: "Settlements")
                }
                .frame(height: 60)
            }
        }
    }

    private func miniStatView(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(EnhancedTheme.primaryBlue)

            Text(value)
                .font(EnhancedTheme.Typography.headline.bold())
                .foregroundColor(Color.dynamicText(colorScheme))

            Text(label)
                .font(EnhancedTheme.Typography.caption)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
        }
        .frame(maxWidth: .infinity)
    }

    private var balanceBreakdown: some View {
        AnimatedCard(delay: 0.2) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                Text("Balance Overview")
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicText(colorScheme))

                ForEach(participants) { participant in
                    BalanceRow(
                        participant: participant,
                        balance: calculateBalance(for: participant),
                        currencyCode: appState.currency.code
                    )
                }
            }
        }
    }

    private var settledCard: some View {
        AnimatedCard(delay: 0.3) {
            VStack(spacing: EnhancedTheme.Spacing.lg) {
                ZStack {
                    // subtle success badge without extra circles around logo
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(EnhancedTheme.successGradient)
                }

                VStack(spacing: 8) {
                    Text(Localizable.string(.allSettled, language: appState.language))
                        .font(EnhancedTheme.Typography.title2)
                        .foregroundColor(EnhancedTheme.successGreen)

                    Text("Everyone has paid their fair share!")
                        .font(EnhancedTheme.Typography.callout)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, EnhancedTheme.Spacing.lg)
        }
    }

    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
            Text(Localizable.string(.whoOwesWhom, language: appState.language))
                .font(EnhancedTheme.Typography.title2)
                .foregroundColor(Color.dynamicText(colorScheme))
                .padding(.horizontal, 4)

            ForEach(Array(calculations.transactions.enumerated()), id: \.element.id) { index, transaction in
                AnimatedTransactionRow(
                    transaction: transaction,
                    currencyCode: appState.currency.code,
                    index: index,
                    shouldAnimate: animateTransactions
                )
            }
        }
    }

    private var exportButton: some View {
        PrimaryActionButton(
            title: "Export Results",
            icon: "square.and.arrow.up"
        ) {
            showingExportSheet = true
        }
        .padding(.top, EnhancedTheme.Spacing.md)
    }

    private func calculateBalance(for participant: Participant) -> Double {
        var balance: Double = 0

        for expense in expenses {
            if expense.paidByParticipant?.id == participant.id {
                balance += expense.amount
            }

            let sharedWith = (expense.sharedWithParticipants?.isEmpty == false)
                ? expense.sharedWithParticipants!
                : participants

            if sharedWith.contains(where: { $0.id == participant.id }) {
                let share = expense.amount / Double(sharedWith.count)
                balance -= share
            }
        }

        return balance
    }
}

// MARK: - Balance Row

struct BalanceRow: View {
    @Environment(\.colorScheme) var colorScheme
    let participant: Participant
    let balance: Double
    let currencyCode: String

    var body: some View {
        HStack {
            Circle()
                .fill(Color(hex: participant.avatarColor))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(participant.initials)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                )

            Text(participant.name)
                .font(EnhancedTheme.Typography.body)
                .foregroundColor(Color.dynamicText(colorScheme))
                .lineLimit(2)
                .layoutPriority(1)

            Spacer()

            HStack(spacing: 8) {
                Text(abs(balance), format: .currency(code: currencyCode))
                    .font(EnhancedTheme.Typography.headline.bold())
                    .foregroundColor(
                        balance > 0.01 ? EnhancedTheme.successGreen :
                        balance < -0.01 ? EnhancedTheme.dangerRed :
                        Color.dynamicTextMuted(colorScheme)
                    )

                if balance > 0.01 {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundColor(EnhancedTheme.successGreen)
                } else if balance < -0.01 {
                    Image(systemName: "arrow.down.circle.fill")
                        .foregroundColor(EnhancedTheme.dangerRed)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Animated Transaction Row

struct AnimatedTransactionRow: View {
    @Environment(\.colorScheme) var colorScheme
    let transaction: DebtTransaction
    let currencyCode: String
    let index: Int
    let shouldAnimate: Bool

    @State private var arrowProgress: CGFloat = 0
    @State private var appeared = false

    var body: some View {
        EnhancedCard {
            HStack(spacing: EnhancedTheme.Spacing.lg) {
                PersonBubble(
                    name: transaction.from,
                    color: EnhancedTheme.dangerRed,
                    icon: "arrow.up"
                )

                VStack(spacing: 8) {
                    ZStack {
                        Capsule()
                            .fill(Color.dynamicSubtle(colorScheme))
                            .frame(height: 4)

                        GeometryReader { geometry in
                            Capsule()
                                .fill(EnhancedTheme.primaryGradient)
                                .frame(width: geometry.size.width * arrowProgress, height: 4)
                        }
                        .frame(height: 4)
                    }
                    .frame(maxWidth: .infinity)

                    Text(transaction.amount, format: .currency(code: currencyCode))
                        .font(EnhancedTheme.Typography.headline.bold())
                        .foregroundStyle(EnhancedTheme.primaryGradient)
                }
                .frame(maxWidth: .infinity)

                PersonBubble(
                    name: transaction.to,
                    color: EnhancedTheme.successGreen,
                    icon: "arrow.down"
                )
            }
        }
        .scaleEffect(appeared ? 1 : 0.8)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(
                .spring(response: 0.6, dampingFraction: 0.7)
                .delay(Double(index) * 0.1)
            ) {
                appeared = true
            }

            if shouldAnimate {
                withAnimation(
                    .easeInOut(duration: 1.0)
                    .delay(Double(index) * 0.1 + 0.3)
                ) {
                    arrowProgress = 1.0
                }
            }
        }
    }
}

struct PersonBubble: View {
    @Environment(\.colorScheme) var colorScheme
    let name: String
    let color: Color
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: color.opacity(0.4), radius: 10, y: 5)

                VStack(spacing: 2) {
                    Text(String(name.prefix(1)))
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Image(systemName: icon)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }

            Text(name)
                .font(EnhancedTheme.Typography.caption.bold())
                .foregroundColor(Color.dynamicText(colorScheme))
                .lineLimit(1)
        }
    }
}

