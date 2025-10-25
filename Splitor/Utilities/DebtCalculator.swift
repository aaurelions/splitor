//
//  DebtCalculator.swift
//  Splitor
//
//  Debt calculation logic
//

import Foundation

struct DebtCalculator {
    static func calculateDebts(participants: [Participant], expenses: [Expense]) -> (total: Double, transactions: [DebtTransaction]) {
        var balances: [String: Double] = [:]
        var totalSpent: Double = 0

        // Initialize balances
        participants.forEach { balances[$0.name] = 0 }

        // Calculate balances
        for expense in expenses {
            guard let paidBy = expense.paidByParticipant else { continue }

            // If sharedWith is nil or empty, assume shared among all participants
            let sharedWith = (expense.sharedWithParticipants?.isEmpty == false)
                ? expense.sharedWithParticipants!
                : participants

            guard !sharedWith.isEmpty else { continue }

            totalSpent += expense.amount
            let share = expense.amount / Double(sharedWith.count)

            balances[paidBy.name, default: 0] += expense.amount

            for person in sharedWith {
                balances[person.name, default: 0] -= share
            }
        }

        // Create debtors and creditors lists
        var debtors: [(name: String, amount: Double)] = []
        var creditors: [(name: String, amount: Double)] = []

        for (name, balance) in balances {
            if balance < -0.01 {
                debtors.append((name, -balance))
            } else if balance > 0.01 {
                creditors.append((name, balance))
            }
        }

        // Sort for consistent results
        debtors.sort { $0.amount > $1.amount }
        creditors.sort { $0.amount > $1.amount }

        // Calculate transactions
        var transactions: [DebtTransaction] = []
        var d = 0, c = 0

        while d < debtors.count && c < creditors.count {
            let amount = min(debtors[d].amount, creditors[c].amount)
            transactions.append(DebtTransaction(
                from: debtors[d].name,
                to: creditors[c].name,
                amount: amount
            ))

            debtors[d].amount -= amount
            creditors[c].amount -= amount

            if debtors[d].amount < 0.01 {
                d += 1
            }
            if creditors[c].amount < 0.01 {
                c += 1
            }
        }

        return (totalSpent, transactions)
    }
}
