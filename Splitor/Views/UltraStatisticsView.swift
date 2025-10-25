//
//  UltraStatisticsView.swift
//  Splitor
//
//  Premium statistics view with animated charts
//

import SwiftUI
import Charts

struct UltraStatisticsView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var selectedTimeframe: Timeframe = .all
    @State private var animateCharts = false

    enum Timeframe: CaseIterable {
        case all
        case week
        case month

        var icon: String {
            switch self {
            case .all: return "infinity"
            case .week: return "calendar.badge.clock"
            case .month: return "calendar"
            }
        }
    }

    // Short, localized titles for compact, single-line buttons
    private func title(for timeframe: Timeframe) -> String {
        switch timeframe {
        case .all:
            // Use existing "All" key if available, otherwise fallback per language
            return Localizable.string(.allFilter, language: appState.language)
        case .week:
            return appState.language == .ukrainian ? "Тиждень" : "Week"
        case .month:
            return appState.language == .ukrainian ? "Місяць" : "Month"
        }
    }

    private var filteredExpenses: [Expense] {
        let now = Date()
        let calendar = Calendar.current

        switch selectedTimeframe {
        case .all:
            return expenses
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
            return expenses.filter { $0.createdAt >= weekAgo }
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now)!
            return expenses.filter { $0.createdAt >= monthAgo }
        }
    }

    private var spendingByPerson: [(name: String, amount: Double, color: String)] {
        var spending: [String: (amount: Double, color: String)] = [:]

        for expense in filteredExpenses {
            guard let paidBy = expense.paidByParticipant else { continue }
            spending[paidBy.name, default: (0, paidBy.avatarColor)].amount += expense.amount
        }

        return spending.map { (name: $0.key, amount: $0.value.amount, color: $0.value.color) }
            .sorted { $0.amount > $1.amount }
    }

    private var spendingByCategory: [(category: ExpenseCategory, amount: Double)] {
        var spending: [ExpenseCategory: Double] = [:]

        for expense in filteredExpenses {
            spending[expense.category, default: 0] += expense.amount
        }

        return spending.map { (category: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    private var totalSpent: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    private var averageExpense: Double {
        filteredExpenses.isEmpty ? 0 : totalSpent / Double(filteredExpenses.count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AdvancedTheme.animatedBackground(colorScheme: colorScheme)

                ScrollView {
                    LazyVStack(spacing: EnhancedTheme.Spacing.lg) {
                        // Timeframe selector
                        timeframeSelector

                        if filteredExpenses.isEmpty {
                            emptyState
                        } else {
                            // Key metrics
                            keyMetricsGrid

                            // Spending by person
                            if !spendingByPerson.isEmpty {
                                spendingByPersonChart
                            }

                            // Spending by category
                            if !spendingByCategory.isEmpty {
                                spendingByCategoryChart
                            }

                            // Insights
                            insightsSection
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(Localizable.string(.statisticsTitle, language: appState.language))
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                    animateCharts = true
                }
            }
        }
    }

    // MARK: - Timeframe Selector (compact & standardized)

    private var timeframeSelector: some View {
        HStack(spacing: 12) {
            ForEach(Timeframe.allCases, id: \.self) { timeframe in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTimeframe = timeframe
                        animateCharts = false
                    }
                    HapticFeedback.selection()

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.spring(response: 0.6)) {
                            animateCharts = true
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: timeframe.icon)
                            .font(.caption)
                        Text(title(for: timeframe))
                            .font(.callout.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(selectedTimeframe == timeframe ? .white : Color.dynamicText(colorScheme))
                    .frame(height: 36)
                    .padding(.horizontal, 14)
                    .background(
                        Capsule()
                            .fill(
                                selectedTimeframe == timeframe
                                    ? EnhancedTheme.primaryGradient
                                    : LinearGradient(
                                        colors: [Color.dynamicSubtle(colorScheme)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                            )
                    )
                    .shadow(
                        color: selectedTimeframe == timeframe
                            ? EnhancedTheme.primaryBlue.opacity(0.3)
                            : Color.clear,
                        radius: 8,
                        y: 4
                    )
                }
                .scaleButtonStyle()
            }
        }
    }

    // MARK: - Key Metrics Grid

    private var keyMetricsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            AnimatedCard(delay: 0.1) {
                MetricCard(
                    icon: "dollarsign.circle.fill",
                    title: Localizable.string(.totalAmountLabel, language: appState.language),
                    value: "\(appState.currency.rawValue)\(String(format: "%.0f", totalSpent))",
                    gradient: EnhancedTheme.primaryGradient,
                    animate: animateCharts
                )
            }

            AnimatedCard(delay: 0.2) {
                MetricCard(
                    icon: "receipt.fill",
                    title: Localizable.string(.totalExpensesCount, language: appState.language),
                    value: "\(filteredExpenses.count)",
                    gradient: AdvancedTheme.sunsetGradient,
                    animate: animateCharts
                )
            }

            AnimatedCard(delay: 0.3) {
                MetricCard(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Average",
                    value: "\(appState.currency.rawValue)\(String(format: "%.0f", averageExpense))",
                    gradient: AdvancedTheme.forestGradient,
                    animate: animateCharts
                )
            }

            AnimatedCard(delay: 0.4) {
                MetricCard(
                    icon: "person.2.fill",
                    title: Localizable.string(.participantsCountLabel, language: appState.language),
                    value: "\(participants.count)",
                    gradient: AdvancedTheme.oceanGradient,
                    animate: animateCharts
                )
            }
        }
    }

    // MARK: - Spending by Person Chart

    private var spendingByPersonChart: some View {
        AnimatedCard(delay: 0.5) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                Label(Localizable.string(.spendingByPerson, language: appState.language), systemImage: "person.2.fill")
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicText(colorScheme))

                if #available(iOS 16.0, *) {
                    Chart(spendingByPerson, id: \.name) { item in
                        BarMark(
                            x: .value("Amount", animateCharts ? item.amount : 0),
                            y: .value("Person", item.name)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: item.color),
                                    Color(hex: item.color).opacity(0.6)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(8)
                    }
                    .frame(height: CGFloat(spendingByPerson.count) * 60)
                    .chartXAxis {
                        AxisMarks(position: .bottom)
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                } else {
                    // Fallback for iOS 15
                    customBarChart
                }

                Divider()

                // Top spender
                if let top = spendingByPerson.first {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(AdvancedTheme.sunsetGradient)
                        Text("Top Spender:")
                            .font(.callout)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                        Spacer()
                        Text(top.name)
                            .font(.headline.bold())
                            .foregroundColor(Color.dynamicText(colorScheme))
                        Text("\(appState.currency.rawValue)\(String(format: "%.0f", top.amount))")
                            .font(.headline.bold())
                            .foregroundStyle(AdvancedTheme.sunsetGradient)
                    }
                }
            }
        }
    }

    private var customBarChart: some View {
        VStack(spacing: 12) {
            ForEach(spendingByPerson, id: \.name) { item in
                HStack(spacing: 12) {
                    Text(item.name)
                        .font(.subheadline.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .frame(width: 60, alignment: .leading)

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.dynamicSubtle(colorScheme))
                                .frame(height: 32)

                            // Progress bar
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: item.color),
                                            Color(hex: item.color).opacity(0.6)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: animateCharts
                                        ? geometry.size.width * CGFloat(item.amount / totalSpent)
                                        : 0,
                                    height: 32
                                )
                                .animation(.spring(response: 0.8, dampingFraction: 0.7), value: animateCharts)
                        }
                    }
                    .frame(height: 32)

                    Text("\(appState.currency.rawValue)\(String(format: "%.0f", item.amount))")
                        .font(.caption.bold())
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                        .frame(width: 70, alignment: .trailing)
                }
            }
        }
    }

    // MARK: - Spending by Category Chart

    private var spendingByCategoryChart: some View {
        AnimatedCard(delay: 0.6) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                Label(Localizable.string(.spendingByCategory, language: appState.language), systemImage: "chart.pie.fill")
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicText(colorScheme))

                ForEach(spendingByCategory, id: \.category) { item in
                    CategoryBar(
                        category: item.category,
                        amount: item.amount,
                        percentage: totalSpent == 0 ? 0 : item.amount / totalSpent,
                        currency: appState.currency.rawValue,
                        animate: animateCharts
                    )
                }
            }
        }
    }

    // MARK: - Insights Section

    private var insightsSection: some View {
        AnimatedCard(delay: 0.7) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                Label("Insights", systemImage: "lightbulb.fill")
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicText(colorScheme))

                VStack(spacing: 12) {
                    if let mostExpensiveCategory = spendingByCategory.first {
                        InsightRow(
                            icon: mostExpensiveCategory.category.rawValue,
                            text: "You spend most on \(mostExpensiveCategory.category.displayName.lowercased())",
                            color: EnhancedTheme.primaryBlue
                        )
                    }

                    if filteredExpenses.count > 0 {
                        let days = max(1, Calendar.current.dateComponents([.day], from: filteredExpenses.last!.createdAt, to: Date()).day ?? 1)
                        let avgPerDay = totalSpent / Double(days)
                        InsightRow(
                            icon: "calendar",
                            text: "Average \(appState.currency.rawValue)\(String(format: "%.0f", avgPerDay)) per day",
                            color: EnhancedTheme.successGreen
                        )
                    }

                    if participants.count > 0 {
                        let avgPerPerson = totalSpent / Double(participants.count)
                        InsightRow(
                            icon: "person.fill",
                            text: "\(appState.currency.rawValue)\(String(format: "%.0f", avgPerPerson)) per person on average",
                            color: EnhancedTheme.secondaryPurple
                        )
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        EmptyStateView(
            icon: "chart.bar",
            title: "No Data",
            description: "Add some expenses to see statistics"
        )
    }
}

// MARK: - Metric Card

struct MetricCard: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let title: String
    let value: String
    let gradient: LinearGradient
    let animate: Bool

    @State private var scale: CGFloat = 0

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(gradient)
                .scaleEffect(animate ? 1 : 0.5)
                .rotationEffect(.degrees(animate ? 0 : -180))

            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .scaleEffect(scale)

                Text(title)
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .onChange(of: animate) { _, newValue in
            if newValue {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    scale = 1
                }
            } else {
                scale = 0
            }
        }
        .onAppear {
            if animate {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    scale = 1
                }
            }
        }
    }
}

// MARK: - Category Bar

struct CategoryBar: View {
    @Environment(\.colorScheme) var colorScheme
    let category: ExpenseCategory
    let amount: Double
    let percentage: Double
    let currency: String
    let animate: Bool

    var categoryColor: Color {
        switch category {
        case .food: return Color(hex: "f59e0b")
        case .drinks: return Color(hex: "06b6d4")
        case .accommodation: return Color(hex: "8b5cf6")
        case .transport: return Color(hex: "3b82f6")
        case .entertainment: return Color(hex: "ec4899")
        case .shopping: return Color(hex: "10b981")
        case .other: return Color(hex: "6b7280")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    Text(category.rawValue)
                        .font(.title3)

                    Text(category.displayName)
                        .font(.subheadline.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(currency)\(String(format: "%.2f", amount))")
                        .font(.headline.bold())
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Text("\(Int(percentage * 100))%")
                        .font(.caption)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.dynamicSubtle(colorScheme))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [categoryColor, categoryColor.opacity(0.6)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: animate ? geometry.size.width * CGFloat(percentage) : 0,
                            height: 8
                        )
                        .animation(.spring(response: 0.8, dampingFraction: 0.7), value: animate)
                }
            }
            .frame(height: 8)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Insight Row

struct InsightRow: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            if icon.count == 1 {
                Text(icon)
                    .font(.title2)
            } else {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
            }

            Text(text)
                .font(.callout)
                .foregroundColor(Color.dynamicText(colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.sm)
                .fill(color.opacity(0.1))
        )
    }
}
