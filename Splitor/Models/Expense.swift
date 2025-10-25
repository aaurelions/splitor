//
//  Expense.swift
//  Splitor
//
//  Model for expense tracking
//

import Foundation
import SwiftData

@Model
final class Expense: Identifiable {
    @Attribute(.unique) var id: UUID
    var expenseDescription: String
    var amount: Double
    var createdAt: Date
    var category: ExpenseCategory

    @Relationship(deleteRule: .nullify)
    var paidByParticipant: Participant?

    @Relationship(deleteRule: .nullify)
    var sharedWithParticipants: [Participant]?

    init(description: String, amount: Double, paidBy: Participant, sharedWith: [Participant], category: ExpenseCategory = .food) {
        self.id = UUID()
        self.expenseDescription = description
        self.amount = amount
        self.paidByParticipant = paidBy
        self.sharedWithParticipants = sharedWith
        self.createdAt = Date()
        self.category = category
    }

    var shareAmount: Double {
        guard let shared = sharedWithParticipants, !shared.isEmpty else { return 0 }
        return amount / Double(shared.count)
    }
}

enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "🍽️"
    case drinks = "🥤"
    case accommodation = "🏠"
    case transport = "🚗"
    case entertainment = "🎬"
    case shopping = "🛍️"
    case other = "📦"

    var displayName: String {
        switch self {
        case .food: return "Food"
        case .drinks: return "Drinks"
        case .accommodation: return "Accommodation"
        case .transport: return "Transport"
        case .entertainment: return "Entertainment"
        case .shopping: return "Shopping"
        case .other: return "Other"
        }
    }
}
