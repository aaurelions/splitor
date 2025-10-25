//
//  SmartSuggestions.swift
//  Splitor
//
//  Smart suggestions engine for better UX
//

import Foundation
import SwiftUI

struct SmartSuggestions {

    // MARK: - Expense Suggestions

    static func suggestDescription(from expenses: [Expense]) -> [String] {
        var suggestions: [String: Int] = [:]

        // Count frequency of descriptions
        for expense in expenses {
            let desc = expense.expenseDescription
            suggestions[desc, default: 0] += 1
        }

        // Return top 5 most frequent
        return suggestions
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { $0.key }
    }

    static func suggestCategory(from description: String) -> ExpenseCategory {
        let lowercased = description.lowercased()

        // Food related keywords
        if lowercased.contains("dinner") || lowercased.contains("lunch") ||
           lowercased.contains("breakfast") || lowercased.contains("restaurant") ||
           lowercased.contains("food") || lowercased.contains("pizza") ||
           lowercased.contains("burger") {
            return .food
        }

        // Drinks related keywords
        if lowercased.contains("coffee") || lowercased.contains("bar") ||
           lowercased.contains("drink") || lowercased.contains("beer") ||
           lowercased.contains("wine") {
            return .drinks
        }

        // Accommodation related keywords
        if lowercased.contains("hotel") || lowercased.contains("airbnb") ||
           lowercased.contains("rent") || lowercased.contains("accommodation") {
            return .accommodation
        }

        // Transport related keywords
        if lowercased.contains("uber") || lowercased.contains("taxi") ||
           lowercased.contains("gas") || lowercased.contains("fuel") ||
           lowercased.contains("parking") || lowercased.contains("bus") ||
           lowercased.contains("train") {
            return .transport
        }

        // Entertainment related keywords
        if lowercased.contains("movie") || lowercased.contains("cinema") ||
           lowercased.contains("concert") || lowercased.contains("show") ||
           lowercased.contains("game") {
            return .entertainment
        }

        // Shopping related keywords
        if lowercased.contains("shop") || lowercased.contains("store") ||
           lowercased.contains("mall") || lowercased.contains("buy") {
            return .shopping
        }

        return .other
    }

    static func suggestAmount(from expenses: [Expense], category: ExpenseCategory) -> Double? {
        let categoryExpenses = expenses.filter { $0.category == category }
        guard !categoryExpenses.isEmpty else { return nil }

        let total = categoryExpenses.reduce(0.0) { $0 + $1.amount }
        return total / Double(categoryExpenses.count)
    }

    static func suggestSplitParticipants(from expenses: [Expense]) -> Set<UUID> {
        guard let lastExpense = expenses.last,
              let sharedWith = lastExpense.sharedWithParticipants else {
            return Set()
        }

        return Set(sharedWith.map { $0.id })
    }

    // MARK: - Participant Suggestions

    static func suggestFrequentPayers(from expenses: [Expense]) -> [String] {
        var payers: [String: Int] = [:]

        for expense in expenses {
            if let payer = expense.paidByParticipant?.name {
                payers[payer, default: 0] += 1
            }
        }

        return payers
            .sorted { $0.value > $1.value }
            .prefix(3)
            .map { $0.key }
    }

    // MARK: - Time-based Suggestions

    static func suggestBasedOnTime() -> ExpenseCategory {
        let hour = Calendar.current.component(.hour, from: Date())

        switch hour {
        case 6..<10: return .food // Breakfast
        case 12..<14: return .food // Lunch
        case 18..<22: return .food // Dinner
        case 22..<24, 0..<2: return .entertainment // Night out
        default: return .other
        }
    }

    // MARK: - Smart Defaults

    static func getSmartDefaults(from expenses: [Expense]) -> SmartDefaults {
        let mostCommonCategory = expenses
            .reduce(into: [:]) { counts, expense in
                counts[expense.category, default: 0] += 1
            }
            .max { $0.value < $1.value }?.key ?? .other

        let averageAmount = expenses.isEmpty ? 0 :
            expenses.reduce(0.0) { $0 + $1.amount } / Double(expenses.count)

        return SmartDefaults(
            category: mostCommonCategory,
            suggestedAmount: averageAmount,
            recentDescriptions: suggestDescription(from: expenses)
        )
    }

    // MARK: - Insights

    static func generateInsights(participants: [Participant], expenses: [Expense]) -> [Insight] {
        var insights: [Insight] = []

        // No data insight
        if expenses.isEmpty {
            insights.append(Insight(
                icon: "info.circle",
                title: "Get Started",
                message: "Add your first expense to start tracking shared costs",
                type: .info
            ))
            return insights
        }

        // Top spender
        var spenders: [String: Double] = [:]
        for expense in expenses {
            if let payer = expense.paidByParticipant?.name {
                spenders[payer, default: 0] += expense.amount
            }
        }
        if let topSpender = spenders.max(by: { $0.value < $1.value }) {
            insights.append(Insight(
                icon: "crown.fill",
                title: "Top Spender",
                message: "\(topSpender.key) has paid the most: \(String(format: "%.0f", topSpender.value))",
                type: .success
            ))
        }

        // Settlement needed
        let unbalanced = participants.filter { participant in
            var balance: Double = 0
            for expense in expenses {
                if expense.paidByParticipant?.id == participant.id {
                    balance += expense.amount
                }
                if let shared = expense.sharedWithParticipants,
                   shared.contains(where: { $0.id == participant.id }) {
                    balance -= expense.shareAmount
                }
            }
            return abs(balance) > 0.01
        }

        if !unbalanced.isEmpty {
            insights.append(Insight(
                icon: "arrow.left.arrow.right.circle",
                title: "Settlement Needed",
                message: "\(unbalanced.count) people need to settle up",
                type: .warning
            ))
        }

        // Frequent category
        let categoryCount = expenses.reduce(into: [:]) { counts, expense in
            counts[expense.category, default: 0] += 1
        }
        if let topCategory = categoryCount.max(by: { $0.value < $1.value }) {
            insights.append(Insight(
                icon: topCategory.key.rawValue,
                title: "Most Common",
                message: "You spend most on \(topCategory.key.displayName)",
                type: .info
            ))
        }

        return insights
    }
}

// MARK: - Supporting Types

struct SmartDefaults {
    let category: ExpenseCategory
    let suggestedAmount: Double
    let recentDescriptions: [String]
}

struct Insight: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let message: String
    let type: InsightType

    enum InsightType {
        case info
        case success
        case warning

        var color: Color {
            switch self {
            case .info: return EnhancedTheme.primaryBlue
            case .success: return EnhancedTheme.successGreen
            case .warning: return EnhancedTheme.warningOrange
            }
        }
    }
}
