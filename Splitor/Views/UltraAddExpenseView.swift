//
//  UltraAddExpenseView.swift
//  Splitor
//
//  Premium add expense view with step wizard and advanced UI
//

import SwiftUI
import SwiftData

struct UltraAddExpenseView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]

    @State private var currentStep = 0
    @State private var description = ""
    @State private var amount = ""
    @State private var selectedPayer: Participant?
    @State private var selectedSharedWith: Set<UUID> = []
    @State private var selectedCategory: ExpenseCategory = .food
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSuccess = false

    private let steps = ["Details", "Amount", "Participants", "Review"]

    var body: some View {
        NavigationStack {
            ZStack {
                // Animated background
                AdvancedTheme.animatedBackground(colorScheme: colorScheme)

                VStack(spacing: 0) {
                    // Progress indicator
                    progressIndicator

                    // Content
                    ScrollView {
                        VStack(spacing: EnhancedTheme.Spacing.xl) {
                            stepContent
                        }
                        .padding()
                    }

                    // Navigation buttons
                    navigationButtons
                }
            }
            .navigationTitle("New Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        HapticFeedback.light()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.dynamicTextMuted(colorScheme))
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .overlay {
                if showSuccess {
                    successOverlay
                }
            }
            .onAppear {
                // Preselect payer and split-with if possible
                if selectedPayer == nil {
                    selectedPayer = participants.first
                }
                if selectedSharedWith.isEmpty, !participants.isEmpty {
                    selectedSharedWith = Set(participants.map { $0.id })
                }
            }
        }
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        VStack(spacing: EnhancedTheme.Spacing.md) {
            HStack(spacing: 8) {
                ForEach(0..<steps.count, id: \.self) { index in
                    VStack(spacing: 8) {
                        // Step circle
                        ZStack {
                            Circle()
                                .fill(
                                    index <= currentStep
                                        ? EnhancedTheme.primaryGradient
                                        : LinearGradient(
                                            colors: [Color.dynamicSubtle(colorScheme)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                )
                                .frame(width: 40, height: 40)

                            if index < currentStep {
                                Image(systemName: "checkmark")
                                    .font(.headline.bold())
                                    .foregroundColor(.white)
                            } else {
                                Text("\(index + 1)")
                                    .font(.headline.bold())
                                    .foregroundColor(
                                        index == currentStep ? .white : Color.dynamicTextMuted(colorScheme)
                                    )
                            }
                        }
                        .scaleEffect(index == currentStep ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3), value: currentStep)

                        // Step label (single line)
                        Text(steps[index])
                            .font(.caption.bold())
                            .foregroundColor(
                                index <= currentStep
                                    ? Color.dynamicText(colorScheme)
                                    : Color.dynamicTextMuted(colorScheme)
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .frame(maxWidth: 100)
                    }

                    if index < steps.count - 1 {
                        // Connecting line
                        Rectangle()
                            .fill(
                                index < currentStep
                                    ? EnhancedTheme.primaryGradient
                                    : LinearGradient(
                                        colors: [Color.dynamicBorder(colorScheme)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                            )
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, EnhancedTheme.Spacing.lg)
        .background(
            Rectangle()
                .fill(Color.dynamicCard(colorScheme))
                .shadow(color: EnhancedTheme.cardShadow(colorScheme: colorScheme), radius: 10, y: 5)
        )
    }

    // MARK: - Step Content

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0: step1Details
        case 1: step2Amount
        case 2: step3Participants
        case 3: step4Review
        default: EmptyView()
        }
    }

    // Step 1: Details
    private var step1Details: some View {
        AnimatedCard(delay: 0.1) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("What did you spend on?", systemImage: "text.alignleft")
                        .font(EnhancedTheme.Typography.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)

                    TextField("e.g., Dinner at restaurant", text: $description)
                        .font(EnhancedTheme.Typography.title3)
                        .padding()
                        .background(Color.dynamicInput(colorScheme))
                        .cornerRadius(EnhancedTheme.CornerRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                                .stroke(
                                    description.isEmpty
                                        ? Color.dynamicBorder(colorScheme)
                                        : EnhancedTheme.primaryBlue,
                                    lineWidth: description.isEmpty ? 1 : 2
                                )
                        )
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Label("Category", systemImage: "square.grid.2x2")
                        .font(EnhancedTheme.Typography.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ],
                        spacing: 12
                    ) {
                        ForEach(ExpenseCategory.allCases, id: \.self) { category in
                            CategorySelectionCard(
                                category: category,
                                isSelected: selectedCategory == category
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedCategory = category
                                }
                                HapticFeedback.selection()
                            }
                        }
                    }
                }
            }
        }
    }

    // Step 2: Amount
    private var step2Amount: some View {
        AnimatedCard(delay: 0.1) {
            VStack(spacing: EnhancedTheme.Spacing.xl) {
                VStack(spacing: 12) {
                    Text("How much?")
                        .font(EnhancedTheme.Typography.title2)
                        .foregroundColor(Color.dynamicText(colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(appState.currency.rawValue)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(EnhancedTheme.primaryGradient)

                        TextField("0.00", text: $amount)
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(EnhancedTheme.primaryGradient)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.vertical, EnhancedTheme.Spacing.lg)
                }

                // Quick amount buttons (single line, fixed height)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Add")
                        .font(EnhancedTheme.Typography.caption)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                        .lineLimit(1)

                    HStack(spacing: 12) {
                        ForEach([10, 20, 50, 100, 200, 500], id: \.self) { quickAmount in
                            Button {
                                let currentAmount = Double(amount) ?? 0
                                amount = String(format: "%.2f", currentAmount + Double(quickAmount))
                                HapticFeedback.light()
                            } label: {
                                Text("+\(quickAmount)")
                                    .font(.headline)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.9)
                                    .frame(height: 36)
                                    .padding(.horizontal, 14)
                                    .foregroundColor(.white)
                                    .background(
                                        RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.sm)
                                            .fill(EnhancedTheme.primaryGradient)
                                    )
                            }
                            .scaleButtonStyle()
                        }
                    }
                }
            }
        }
    }

    // Step 3: Participants
    private var step3Participants: some View {
        VStack(spacing: EnhancedTheme.Spacing.lg) {
            AnimatedCard(delay: 0.1) {
                VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                    HStack {
                        Label("Who paid?", systemImage: "creditcard.fill")
                            .font(EnhancedTheme.Typography.headline)
                            .foregroundColor(Color.dynamicText(colorScheme))
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)

                        Spacer()
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 12) {
                        ForEach(participants) { participant in
                            PayerSelectionCard(
                                participant: participant,
                                isSelected: selectedPayer?.id == participant.id
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedPayer = participant
                                }
                                HapticFeedback.selection()
                            }
                        }
                    }
                }
            }

            AnimatedCard(delay: 0.2) {
                VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                    HStack {
                        Label("Split with", systemImage: "person.2.fill")
                            .font(EnhancedTheme.Typography.headline)
                            .foregroundColor(Color.dynamicText(colorScheme))
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)

                        Spacer()

                        Button {
                            toggleSelectAll()
                            HapticFeedback.light()
                        } label: {
                            Text(selectedSharedWith.count == participants.count ? "Clear All" : "Select All")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundStyle(EnhancedTheme.primaryGradient)
                        }
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 12) {
                        ForEach(participants) { participant in
                            SplitSelectionCard(
                                participant: participant,
                                isSelected: selectedSharedWith.contains(participant.id)
                            ) {
                                toggleParticipant(participant)
                                HapticFeedback.selection()
                            }
                        }
                    }

                    if !selectedSharedWith.isEmpty, let amountValue = Double(amount), amountValue > 0 {
                        Divider()

                        HStack {
                            Text("Each person pays:")
                                .font(.callout)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                .lineLimit(1)

                            Spacer()

                            Text("\(appState.currency.rawValue)\(String(format: "%.2f", amountValue / Double(selectedSharedWith.count)))")
                                .font(.headline.bold())
                                .foregroundStyle(EnhancedTheme.successGradient)
                                .lineLimit(1)
                        }
                        .padding(.top, 8)
                    }
                }
            }
        }
    }

    // Step 4: Review
    private var step4Review: some View {
        AnimatedCard(delay: 0.1) {
            VStack(spacing: EnhancedTheme.Spacing.lg) {
                Text("Review Expense")
                    .font(EnhancedTheme.Typography.title2)
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)

                VStack(spacing: EnhancedTheme.Spacing.md) {
                    ReviewRow(
                        icon: "text.alignleft",
                        label: "Description",
                        value: description
                    )

                    ReviewRow(
                        icon: selectedCategory.rawValue,
                        label: "Category",
                        value: selectedCategory.displayName
                    )

                    ReviewRow(
                        icon: "dollarsign.circle.fill",
                        label: "Amount",
                        value: "\(appState.currency.rawValue)\(amount)"
                    )

                    if let payer = selectedPayer {
                        ReviewRow(
                            icon: "creditcard.fill",
                            label: "Paid by",
                            value: payer.name
                        )
                    }

                    ReviewRow(
                        icon: "person.2.fill",
                        label: "Split with",
                        value: "\(selectedSharedWith.count) people"
                    )

                    if let amountValue = Double(amount), amountValue > 0, !selectedSharedWith.isEmpty {
                        Divider()

                        HStack {
                            Text("Each person owes:")
                                .font(.callout)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                .lineLimit(1)

                            Spacer()

                            Text("\(appState.currency.rawValue)\(String(format: "%.2f", amountValue / Double(selectedSharedWith.count)))")
                                .font(.title3.bold())
                                .foregroundStyle(EnhancedTheme.successGradient)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Navigation Buttons

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            if currentStep > 0 {
                SecondaryButton(title: "Back", icon: "chevron.left") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        currentStep -= 1
                    }
                }
            }

            if currentStep < steps.count - 1 {
                PrimaryActionButton(
                    title: "Continue",
                    icon: "chevron.right"
                ) {
                    if validateCurrentStep() {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            currentStep += 1
                        }
                    }
                }
            } else {
                PrimaryActionButton(
                    title: "Add Expense",
                    icon: "checkmark.circle.fill"
                ) {
                    addExpense()
                }
            }
        }
        .padding()
        .background(
            Rectangle()
                .fill(Color.dynamicCard(colorScheme))
                .shadow(color: EnhancedTheme.cardShadow(colorScheme: colorScheme), radius: 10, y: -5)
        )
    }

    // MARK: - Success Overlay

    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                SuccessAnimationView()

                Text("Expense Added!")
                    .font(.title.bold())
                    .foregroundColor(.white)
            }
        }
        .transition(.opacity)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation {
                    showSuccess = false
                }
                dismiss() // Dismiss quickly so main screens update via @Query
            }
        }
    }

    // MARK: - Helper Functions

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

    private func validateCurrentStep() -> Bool {
        switch currentStep {
        case 0:
            if description.trimmingCharacters(in: .whitespaces).isEmpty {
                errorMessage = "Please enter a description"
                showError = true
                HapticFeedback.error()
                return false
            }
        case 1:
            guard let amountValue = Double(amount), amountValue > 0 else {
                errorMessage = "Please enter a valid amount"
                showError = true
                HapticFeedback.error()
                return false
            }
        case 2:
            if selectedPayer == nil {
                errorMessage = "Please select who paid"
                showError = true
                HapticFeedback.error()
                return false
            }
            if selectedSharedWith.isEmpty {
                errorMessage = "Please select who to share with"
                showError = true
                HapticFeedback.error()
                return false
            }
        default:
            break
        }
        return true
    }

    private func addExpense() {
        guard validateCurrentStep() else { return }

        let sharedParticipants = participants.filter { selectedSharedWith.contains($0.id) }
        guard let payer = selectedPayer, let amountValue = Double(amount) else { return }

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
        withAnimation {
            showSuccess = true
        }
    }
}

// MARK: - Category Selection Card

struct CategorySelectionCard: View {
    @Environment(\.colorScheme) var colorScheme
    let category: ExpenseCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(category.rawValue)
                    .font(.system(size: 36))

                Text(category.displayName)
                    .font(.caption.bold())
                    .foregroundColor(
                        isSelected ? .white : Color.dynamicText(colorScheme)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .fill(
                        isSelected
                            ? EnhancedTheme.primaryGradient
                            : LinearGradient(
                                colors: [Color.dynamicSubtle(colorScheme)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                    .stroke(
                        isSelected ? Color.clear : Color.dynamicBorder(colorScheme),
                        lineWidth: 1
                    )
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .shadow(
                color: isSelected ? EnhancedTheme.primaryBlue.opacity(0.3) : Color.clear,
                radius: 10,
                y: 5
            )
        }
        .scaleButtonStyle()
    }
}

// MARK: - Payer Selection Card

struct PayerSelectionCard: View {
    @Environment(\.colorScheme) var colorScheme
    let participant: Participant
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(
                            isSelected
                                ? EnhancedTheme.primaryGradient
                                : LinearGradient(
                                    colors: [Color(hex: participant.avatarColor).opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                        .frame(width: 60, height: 60)

                    Text(participant.initials)
                        .font(.title3.bold())
                        .foregroundColor(isSelected ? .white : Color(hex: participant.avatarColor))

                    if isSelected {
                        Circle()
                            .stroke(EnhancedTheme.primaryBlue, lineWidth: 3)
                            .frame(width: 60, height: 60)
                    }
                }

                Text(participant.name)
                    .font(.caption2.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(width: 70)
            }
        }
        .scaleButtonStyle()
    }
}

// MARK: - Split Selection Card

struct SplitSelectionCard: View {
    @Environment(\.colorScheme) var colorScheme
    let participant: Participant
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color(hex: participant.avatarColor).opacity(0.3))
                        .frame(width: 60, height: 60)

                    Text(participant.initials)
                        .font(.title3.bold())
                        .foregroundColor(Color(hex: participant.avatarColor))

                    if isSelected {
                        Circle()
                            .fill(EnhancedTheme.successGreen)
                            .frame(width: 24, height: 24)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.caption.bold())
                                    .foregroundColor(.white)
                            )
                            .offset(x: 20, y: -20)
                    }
                }

                Text(participant.name)
                    .font(.caption2.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(width: 70)
            }
        }
        .scaleButtonStyle()
    }
}

// MARK: - Review Row

struct ReviewRow: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            if icon.count == 1 {
                Text(icon)
                    .font(.title2)
            } else {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(EnhancedTheme.primaryGradient)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(1)

                Text(value)
                    .font(.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }
}
