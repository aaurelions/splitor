//
//  EnhancedExpensesView.swift
//  Splitor
//
//  Enhanced expenses view with swipe actions and animations
//

import SwiftUI
import SwiftData

struct EnhancedExpensesView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var selectedExpense: Expense?
    @State private var expenseToDelete: Expense?
    @State private var showingDeleteAlert = false
    @State private var searchText = ""
    @State private var selectedCategory: ExpenseCategory?

    private var filteredExpenses: [Expense] {
        var filtered = expenses

        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.expenseDescription.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        return filtered
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.dynamicBackground(colorScheme)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header with stats
                    headerSection
                        .padding()

                    // Category filter
                    categoryFilterSection
                        .padding(.horizontal)

                    // Expense list
                    if filteredExpenses.isEmpty {
                        emptyState
                    } else {
                        expensesList
                    }
                }
            }
            .navigationTitle(Localizable.string(.expenseLogTitle, language: appState.language))
            .searchable(text: $searchText, prompt: Localizable.string(.searchExpensesPrompt, language: appState.language))
            .sheet(item: $selectedExpense) { expense in
                UltraExpenseDetailView(expense: expense)
            }
            .alert(Localizable.string(.areYouSure, language: appState.language), isPresented: $showingDeleteAlert, presenting: expenseToDelete) { expense in
                Button(Localizable.string(.cancelBtn, language: appState.language), role: .cancel) {
                    expenseToDelete = nil
                }
                Button(Localizable.string(.deleteBtn, language: appState.language), role: .destructive) {
                    deleteExpense(expense)
                }
            } message: { _ in
                Text(Localizable.string(.confirmRemoveExpense, language: appState.language))
            }
        }
    }

    private var headerSection: some View {
        HStack(spacing: EnhancedTheme.Spacing.lg) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(filteredExpenses.count)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(EnhancedTheme.primaryGradient)

                Text(Localizable.string(.expensesTab, language: appState.language))
                    .font(EnhancedTheme.Typography.callout)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(totalAmount, format: .currency(code: appState.currency.code))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(Localizable.string(.totalAmountLabel, language: appState.language))
                    .font(EnhancedTheme.Typography.callout)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(1)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.lg)
                .fill(Color.dynamicCard(colorScheme))
                .shadow(color: EnhancedTheme.cardShadow(colorScheme: colorScheme), radius: 10, y: 5)
        )
    }

    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: EnhancedTheme.Spacing.sm) {
                // All categories
                CategoryChip(
                    icon: "square.grid.2x2",
                    title: Localizable.string(.allFilter, language: appState.language),
                    isSelected: selectedCategory == nil
                ) {
                    withAnimation {
                        selectedCategory = nil
                    }
                    HapticFeedback.selection()
                }

                ForEach(ExpenseCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        icon: category.rawValue,
                        title: category.displayName,
                        isSelected: selectedCategory == category
                    ) {
                        withAnimation {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                        HapticFeedback.selection()
                    }
                }
            }
            .padding(.vertical, EnhancedTheme.Spacing.sm)
        }
    }

    private var expensesList: some View {
        ScrollView {
            LazyVStack(spacing: EnhancedTheme.Spacing.md) {
                ForEach(Array(filteredExpenses.enumerated()), id: \.element.id) { index, expense in
                    EnhancedExpenseRow(
                        expense: expense,
                        currencyCode: appState.currency.code,
                        index: index
                    )
                    .onTapGesture {
                        selectedExpense = expense
                        HapticFeedback.light()
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            expenseToDelete = expense
                            showingDeleteAlert = true
                        } label: {
                            Label(Localizable.string(.deleteBtn, language: appState.language), systemImage: "trash.fill")
                        }
                    }
                    .transition(
                        AnyTransition.asymmetric(
                            insertion: AnyTransition.move(edge: .trailing).combined(with: AnyTransition.opacity),
                            removal: AnyTransition.move(edge: .leading).combined(with: AnyTransition.opacity)
                        )
                    )
                }
            }
            .padding()
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "receipt",
            title: Localizable.string(.noExpenses, language: appState.language),
            description: searchText.isEmpty
                ? "Start tracking your shared expenses"
                : "No expenses match your search"
        )
    }

    private var totalAmount: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    private func deleteExpense(_ expense: Expense) {
        withAnimation {
            modelContext.delete(expense)
            try? modelContext.save()
        }
        HapticFeedback.success()
    }
}

// MARK: - Enhanced Expense Row

struct EnhancedExpenseRow: View {
    @Environment(\.colorScheme) var colorScheme
    let expense: Expense
    let currencyCode: String
    let index: Int

    @State private var appeared = false

    var body: some View {
        HStack(spacing: EnhancedTheme.Spacing.md) {
            // Category icon with gradient background
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                categoryColor.opacity(0.3),
                                categoryColor.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)

                Text(expense.category.rawValue)
                    .font(.system(size: 28))
            }

            // Expense details
            VStack(alignment: .leading, spacing: 6) {
                Text(expense.expenseDescription)
                    .font(EnhancedTheme.Typography.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))
                    .lineLimit(2)
                    .layoutPriority(1)

                if let paidBy = expense.paidByParticipant {
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill")
                            .font(.caption2)
                        Text(paidBy.name)
                            .font(EnhancedTheme.Typography.caption)
                            .lineLimit(1)
                    }
                    .foregroundStyle(EnhancedTheme.primaryGradient)
                }

                if let sharedWith = expense.sharedWithParticipants, !sharedWith.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption2)
                        Text("\(sharedWith.count) people")
                            .font(EnhancedTheme.Typography.caption)
                    }
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }
            }

            Spacer()

            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(expense.amount, format: .currency(code: currencyCode))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(expense.createdAt, style: .relative)
                    .font(EnhancedTheme.Typography.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
            }

            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Color.dynamicTextMuted(colorScheme))
        }
        .padding(EnhancedTheme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                .fill(Color.dynamicCard(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.md)
                        .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
                )
                .shadow(
                    color: EnhancedTheme.cardShadow(colorScheme: colorScheme),
                    radius: 8,
                    y: 4
                )
        )
        .scaleEffect(appeared ? 1 : 0.8)
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : 50)
        .onAppear {
            withAnimation(
                .spring(response: 0.6, dampingFraction: 0.8)
                .delay(Double(index) * 0.05)
            ) {
                appeared = true
            }
        }
    }

    private var categoryColor: Color {
        switch expense.category {
        case .food: return Color(hex: "f59e0b")
        case .drinks: return Color(hex: "06b6d4")
        case .accommodation: return Color(hex: "8b5cf6")
        case .transport: return Color(hex: "3b82f6")
        case .entertainment: return Color(hex: "ec4899")
        case .shopping: return Color(hex: "10b981")
        case .other: return Color(hex: "6b7280")
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if icon.count == 1 {
                    Text(icon)
                        .font(.caption)
                } else {
                    Image(systemName: icon)
                        .font(.caption)
                }

                Text(title)
                    .font(EnhancedTheme.Typography.caption.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
            }
            .foregroundColor(isSelected ? .white : Color.dynamicText(colorScheme))
            .padding(.horizontal, EnhancedTheme.Spacing.sm)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? EnhancedTheme.primaryGradient
                            : LinearGradient(
                                colors: [Color.dynamicSubtle(colorScheme)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                    )
            )
            .overlay(
                Capsule()
                    .stroke(
                        isSelected ? Color.clear : Color.dynamicBorder(colorScheme),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isSelected ? EnhancedTheme.primaryBlue.opacity(0.3) : Color.clear,
                radius: 8,
                y: 4
            )
        }
        .pressAnimation()
    }
}

