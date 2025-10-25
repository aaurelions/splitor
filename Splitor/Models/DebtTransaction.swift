//
//  DebtTransaction.swift
//  Splitor
//
//  Model for calculated debt transactions
//

import Foundation

struct DebtTransaction: Identifiable, Hashable {
    let id = UUID()
    let from: String
    let to: String
    let amount: Double

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: DebtTransaction, rhs: DebtTransaction) -> Bool {
        lhs.id == rhs.id
    }
}
