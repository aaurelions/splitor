//
//  UndoManager.swift
//  Splitor
//
//  Undo/Redo functionality for better UX
//

import SwiftUI
import SwiftData
import Combine

final class SplitorUndoManager: ObservableObject {
    @Published var canUndo = false
    @Published var canRedo = false
    @Published var lastAction: String?

    private var undoStack: [UndoableAction] = []
    private var redoStack: [UndoableAction] = []
    private let maxStackSize = 20

    func registerAction(_ action: UndoableAction) {
        undoStack.append(action)
        redoStack.removeAll()

        // Limit stack size
        if undoStack.count > maxStackSize {
            undoStack.removeFirst()
        }

        updateState()
        lastAction = action.description
    }

    func undo(modelContext: ModelContext) {
        guard let action = undoStack.popLast() else { return }

        action.undo(modelContext: modelContext)
        redoStack.append(action)

        updateState()
        HapticFeedback.light()
    }

    func redo(modelContext: ModelContext) {
        guard let action = redoStack.popLast() else { return }

        action.redo(modelContext: modelContext)
        undoStack.append(action)

        updateState()
        HapticFeedback.light()
    }

    private func updateState() {
        canUndo = !undoStack.isEmpty
        canRedo = !redoStack.isEmpty
    }
}

// MARK: - Undoable Action Protocol

protocol UndoableAction {
    var description: String { get }
    func undo(modelContext: ModelContext)
    func redo(modelContext: ModelContext)
}

// MARK: - Add Participant Action

struct AddParticipantAction: UndoableAction {
    let participant: Participant

    var description: String {
        "Added participant \(participant.name)"
    }

    func undo(modelContext: ModelContext) {
        modelContext.delete(participant)
        try? modelContext.save()
    }

    func redo(modelContext: ModelContext) {
        modelContext.insert(participant)
        try? modelContext.save()
    }
}

// MARK: - Delete Participant Action

struct DeleteParticipantAction: UndoableAction {
    let participant: Participant

    var description: String {
        "Deleted participant \(participant.name)"
    }

    func undo(modelContext: ModelContext) {
        modelContext.insert(participant)
        try? modelContext.save()
    }

    func redo(modelContext: ModelContext) {
        modelContext.delete(participant)
        try? modelContext.save()
    }
}

// MARK: - Add Expense Action

struct AddExpenseAction: UndoableAction {
    let expense: Expense

    var description: String {
        "Added expense \(expense.expenseDescription)"
    }

    func undo(modelContext: ModelContext) {
        modelContext.delete(expense)
        try? modelContext.save()
    }

    func redo(modelContext: ModelContext) {
        modelContext.insert(expense)
        try? modelContext.save()
    }
}

// MARK: - Delete Expense Action

struct DeleteExpenseAction: UndoableAction {
    let expense: Expense

    var description: String {
        "Deleted expense \(expense.expenseDescription)"
    }

    func undo(modelContext: ModelContext) {
        modelContext.insert(expense)
        try? modelContext.save()
    }

    func redo(modelContext: ModelContext) {
        modelContext.delete(expense)
        try? modelContext.save()
    }
}
