//
//  StatisticsView.swift
//  Splitor
//
//  Statistics view with spending insights and charts
//

import SwiftUI
import Charts

struct StatisticsView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    private var spendingByPerson: [(name: String, amount: Double, color: String)] {
        var spending: [String: (amount: Double, color: String)] = [:]

        for expense in expenses {
            guard let paidBy = expense.paidByParticipant else { continue }
            spending[paidBy.name, default: (0, paidBy.avatarColor)].amount += expense.amount
        }

        return spending.map { (name: $0.key, amount: $0.value.amount, color: $0.value.color) }
            .sorted { $0.amount > $1.amount }
    }

    private var spendingByCategory: [(category: ExpenseCategory, amount: Double)] {
        var spending: [ExpenseCategory: Double] = [:]

        for expense in expenses {
            spending[expense.category, default: 0] += expense.amount
        }

        return spending.map { (category: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    private var totalSpent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if expenses.isEmpty {
                        emptyStateView
                    } else {
                        // Overview Stats
                        overviewCards

                        // Spending by Person
                        if !spendingByPerson.isEmpty {
                            spendingByPersonView
                        }

                        // Spending by Category
                        if !spendingByCategory.isEmpty {
                            spendingByCategoryView
                        }
                    }
                }
                .padding()
            }
            .background(backgroundGradient)
            .navigationTitle(Localizable.string(.statisticsTitle, language: appState.language))
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar")
                .font(.system(size: 60))
                .foregroundColor(Color.dynamicTextMuted(colorScheme))

            Text("No statistics available yet")
                .font(.headline)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))

            Text("Add some expenses to see insights")
                .font(.subheadline)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private var overviewCards: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                StatCard(
                    title: "Total Spent",
                    value: "\(appState.currency.rawValue)\(String(format: "%.0f", totalSpent))",
                    icon: "dollarsign.circle.fill",
                    color: Theme.primaryBlue
                )

                StatCard(
                    title: "Expenses",
                    value: "\(expenses.count)",
                    icon: "receipt.fill",
                    color: Theme.dangerRed
                )
            }

            HStack(spacing: 16) {
                StatCard(
                    title: "Average",
                    value: "\(appState.currency.rawValue)\(String(format: "%.0f", expenses.isEmpty ? 0 : totalSpent / Double(expenses.count)))",
                    icon: "chart.line.uptrend.xyaxis",
                    color: Theme.successGreen
                )

                StatCard(
                    title: "Participants",
                    value: "\(participants.count)",
                    icon: "person.3.fill",
                    color: Theme.warningYellow
                )
            }
        }
    }

    private var spendingByPersonView: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Label(Localizable.string(.spendingByPerson, language: appState.language), systemImage: "person.2.fill")
                    .font(.title3.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))

                if #available(iOS 16.0, *) {
                    Chart(spendingByPerson, id: \.name) { item in
                        BarMark(
                            x: .value("Amount", item.amount),
                            y: .value("Person", item.name)
                        )
                        .foregroundStyle(Color(hex: item.color))
                        .cornerRadius(8)
                    }
                    .frame(height: CGFloat(spendingByPerson.count) * 50)
                    .chartXAxis {
                        AxisMarks(position: .bottom)
                    }
                } else {
                    // Fallback for iOS 15
                    VStack(spacing: 12) {
                        ForEach(spendingByPerson, id: \.name) { item in
                            HStack {
                                Text(item.name)
                                    .font(.subheadline.bold())
                                    .foregroundColor(Color.dynamicText(colorScheme))
                                    .frame(width: 60, alignment: .leading)

                                GeometryReader { geometry in
                                    HStack(spacing: 0) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color(hex: item.color))
                                            .frame(width: geometry.size.width * CGFloat(item.amount / totalSpent))

                                        Spacer()
                                    }
                                }
                                .frame(height: 24)

                                Text("\(appState.currency.rawValue)\(String(format: "%.0f", item.amount))")
                                    .font(.caption.bold())
                                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                    .frame(width: 70, alignment: .trailing)
                            }
                        }
                    }
                }
            }
        }
    }

    private var spendingByCategoryView: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Label(Localizable.string(.spendingByCategory, language: appState.language), systemImage: "chart.pie.fill")
                    .font(.title3.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))

                VStack(spacing: 12) {
                    ForEach(spendingByCategory, id: \.category) { item in
                        HStack {
                            Text(item.category.rawValue)
                                .font(.title2)

                            Text(item.category.displayName)
                                .font(.subheadline.bold())
                                .foregroundColor(Color.dynamicText(colorScheme))

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(appState.currency.rawValue)\(String(format: "%.2f", item.amount))")
                                    .font(.headline.bold())
                                    .foregroundColor(Color.dynamicText(colorScheme))

                                Text("\(Int((item.amount / totalSpent) * 100))%")
                                    .font(.caption)
                                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                            }
                        }
                        .padding(12)
                        .background(Color.dynamicSubtle(colorScheme))
                        .cornerRadius(8)
                    }
                }
            }
        }
    }

    private var backgroundGradient: some View {
        Color.dynamicBackground(colorScheme)
            .ignoresSafeArea()
    }
}

struct StatCard: View {
    @Environment(\.colorScheme) var colorScheme
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(color)

                Text(value)
                    .font(.title2.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(title)
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
            }
            .frame(maxWidth: .infinity)
        }
    }
}
