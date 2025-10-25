//
//  Participant.swift
//  Splitor
//
//  Model for expense participants
//

import Foundation
import SwiftData

@Model
final class Participant: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var colorIndex: Int
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Expense.paidByParticipant)
    var paidExpenses: [Expense]?

    @Relationship(deleteRule: .nullify)
    var sharedExpenses: [Expense]?

    init(name: String, colorIndex: Int = 0) {
        self.id = UUID()
        self.name = name
        self.colorIndex = colorIndex
        self.createdAt = Date()
    }

    // Avatar colors matching the HTML design
    static let avatarColors: [String] = [
        "#f87171", "#fb923c", "#fbbf24", "#a3e635", "#4ade80",
        "#34d399", "#2dd4bf", "#22d3ee", "#38bdf8", "#60a5fa",
        "#818cf8", "#a78bfa", "#c084fc", "#e879f9", "#f472b6"
    ]

    var avatarColor: String {
        Participant.avatarColors[colorIndex % Participant.avatarColors.count]
    }

    var initials: String {
        String(name.prefix(1)).uppercased()
    }
}
