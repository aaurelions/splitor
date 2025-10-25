//
//  AddExpenseView.swift
//  Splitor
//
//  View for adding new expenses with avatar selection
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]

    @State private var description = ""
    @State private var amount = ""
    @State private var selectedPayer: Participant?
    @State private var selectedSharedWith: Set<UUID> = []
    @State private var selectedCategory: ExpenseCategory = .food
    @State private var showError = false
    @State private var errorMessage = ""

    @FocusState private var focusedField: Field?

    enum Field {
        case description
        case amount
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Localizable.string(.descriptionLabel, language: appState.language))
                            .font(.subheadline.bold())
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))

                        TextField(Localizable.string(.descriptionPlaceholder, language: appState.language), text: $description)
                            .textFieldStyle(CustomTextFieldStyle(colorScheme: colorScheme))
                            .focused($focusedField, equals: .description)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .amount
                            }
                    }

                    HStack(spacing: 16) {
                        // Amount
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Localizable.string(.amountLabel, language: appState.language))
                                .font(.subheadline.bold())
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))

                            HStack {
                                Text(appState.currency.rawValue)
                                    .font(.title3.bold())
                                    .foregroundColor(Color.dynamicText(colorScheme))

                                TextField(Localizable.string(.amountPlaceholder, language: appState.language), text: $amount)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(CustomTextFieldStyle(colorScheme: colorScheme))
                                    .focused($focusedField, equals: .amount)
                            }
                        }

                        // Category
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Localizable.string(.categoryLabel, language: appState.language))
                                .font(.subheadline.bold())
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))

                            Menu {
                                ForEach(ExpenseCategory.allCases, id: \.self) { category in
                                    Button {
                                        selectedCategory = category
                                        HapticFeedback.selection()
                                    } label: {
                                        Label(category.displayName, systemImage: "checkmark")
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedCategory.rawValue)
                                        .font(.title2)
                                    Text(selectedCategory.displayName)
                                        .font(.body)
                                        .foregroundColor(Color.dynamicText(colorScheme))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.caption)
                                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                }
                                .padding(12)
                                .background(Color.dynamicInput(colorScheme))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
                                )
                            }
                        }
                    }

                    // Paid By
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Localizable.string(.paidByLabel, language: appState.language))
                            .font(.subheadline.bold())
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))

                        Menu {
                            ForEach(participants) { participant in
                                Button {
                                    selectedPayer = participant
                                    HapticFeedback.selection()
                                } label: {
                                    Label(participant.name, systemImage: "checkmark")
                                }
                            }
                        } label: {
                            HStack {
                                if let payer = selectedPayer {
                                    Text(payer.name)
                                        .foregroundColor(Color.dynamicText(colorScheme))
                                } else {
                                    Text(Localizable.string(.selectPayer, language: appState.language))
                                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                }
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                            }
                            .padding(12)
                            .background(Color.dynamicInput(colorScheme))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
                            )
                        }
                    }

                    // Shared Among
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(Localizable.string(.sharedAmongLabel, language: appState.language))
                                .font(.subheadline.bold())
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))

                            Spacer()

                            Button {
                                toggleSelectAll()
                                HapticFeedback.light()
                            } label: {
                                Text(Localizable.string(.selectAllBtn, language: appState.language))
                                    .font(.caption.bold())
                                    .foregroundColor(Theme.primaryBlue)
                            }
                        }

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 12) {
                            ForEach(participants) { participant in
                                SelectableAvatarView(
                                    participant: participant,
                                    isSelected: selectedSharedWith.contains(participant.id)
                                ) {
                                    toggleParticipant(participant)
                                    HapticFeedback.selection()
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.dynamicSubtle(colorScheme))
                        .cornerRadius(12)
                    }

                    // Add Button
                    Button {
                        addExpense()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text(Localizable.string(.addExpenseBtn, language: appState.language))
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.primaryBlue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: Theme.primaryBlue.opacity(0.3), radius: 10, y: 5)
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.dynamicBackground(colorScheme).ignoresSafeArea())
            .navigationTitle(Localizable.string(.addExpenseTitle, language: appState.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Localizable.string(.cancelBtn, language: appState.language)) {
                        dismiss()
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(Localizable.string(.done, language: appState.language)) {
                        focusedField = nil
                    }
                }
            }
            .alert(Localizable.string(.errorTitle, language: appState.language), isPresented: $showError) {
                Button(Localizable.string(.ok, language: appState.language), role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .onTapGesture {
                focusedField = nil
            }
            .onAppear {
                selectedPayer = participants.first
            }
        }
    }

    private func toggleParticipant(_ participant: Participant) {
        if selectedSharedWith.contains(participant.id) {
            selectedSharedWith.remove(participant.id)
        } else {
            selectedSharedWith.insert(participant.id)
        }
    }

    private func toggleSelectAll() {
        if selectedSharedWith.count == participants.count {
            selectedSharedWith.removeAll()
        } else {
            selectedSharedWith = Set(participants.map { $0.id })
        }
    }

    private func addExpense() {
        guard !description.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = Localizable.string(.enterDescription, language: appState.language)
            showError = true
            HapticFeedback.error()
            return
        }

        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = Localizable.string(.enterValidAmount, language: appState.language)
            showError = true
            HapticFeedback.error()
            return
        }

        guard let payer = selectedPayer else {
            errorMessage = Localizable.string(.selectWhoPaid, language: appState.language)
            showError = true
            HapticFeedback.error()
            return
        }

        guard !selectedSharedWith.isEmpty else {
            errorMessage = Localizable.string(.selectWhoToShare, language: appState.language)
            showError = true
            HapticFeedback.error()
            return
        }

        let sharedParticipants = participants.filter { selectedSharedWith.contains($0.id) }

        let expense = Expense(
            description: description.trimmingCharacters(in: .whitespaces),
            amount: amountValue,
            paidBy: payer,
            sharedWith: sharedParticipants,
            category: selectedCategory
        )

        modelContext.insert(expense)
        try? modelContext.save()

        HapticFeedback.success()
        dismiss()
    }
}

struct SelectableAvatarView: View {
    let participant: Participant
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: isSelected ? [
                            Theme.primaryBlue,
                            Theme.primaryBlue.opacity(0.7)
                        ] : [
                            Color(hex: participant.avatarColor).opacity(0.3),
                            Color(hex: participant.avatarColor).opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Text(participant.initials)
                        .font(.headline.bold())
                        .foregroundColor(isSelected ? .white : Color(hex: participant.avatarColor))
                )
                .overlay(
                    Circle()
                        .stroke(isSelected ? Theme.primaryBlue : Color.clear, lineWidth: 3)
                )
                .scaleEffect(isSelected ? 1.1 : 1.0)
                .animation(.spring(response: 0.3), value: isSelected)

            Text(participant.name)
                .font(.caption2.bold())
                .foregroundColor(Color.dynamicText(.light))
                .lineLimit(1)
        }
        .onTapGesture {
            onTap()
        }
    }
}
