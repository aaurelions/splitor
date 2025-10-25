//
//  UltraExpenseDetailView.swift
//  Splitor
//
//  Premium expense detail view with animations
//

import SwiftUI

struct UltraExpenseDetailView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    let expense: Expense

    @State private var appeared = false
    @State private var showShareSheet = false

    var categoryColor: Color {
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

    var body: some View {
        NavigationStack {
            ZStack {
                AdvancedTheme.animatedBackground(colorScheme: colorScheme)

                ScrollView {
                    LazyVStack(spacing: EnhancedTheme.Spacing.xl) {
                        // Hero section
                        heroSection

                        // Amount card
                        amountCard

                        // Description card
                        descriptionCard

                        // Paid by card
                        if let paidBy = expense.paidByParticipant {
                            paidByCard(paidBy)
                        }

                        // Shared with card
                        if let sharedWith = expense.sharedWithParticipants, !sharedWith.isEmpty {
                            sharedWithCard(sharedWith)
                        }

                        // Details card
                        detailsCard
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Expense Details")
                        .font(.headline)
                        .foregroundColor(Color.dynamicText(colorScheme))
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(EnhancedTheme.primaryGradient)
                    }
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                    appeared = true
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [generateShareText()])
            }
        }
    }

    // MARK: - Hero Section

    private var heroSection: some View {
        VStack(spacing: 20) {
            ZStack {
                // Category icon only (removed big circles behind)
                Text(expense.category.rawValue)
                    .font(.system(size: 80))
                    .scaleEffect(appeared ? 1 : 0.3)
                    .rotationEffect(.degrees(appeared ? 0 : 180))
            }

            Text(expense.category.displayName)
                .font(EnhancedTheme.Typography.title2)
                .foregroundColor(Color.dynamicText(colorScheme))
                .opacity(appeared ? 1 : 0)
        }
    }

    // MARK: - Amount Card

    private var amountCard: some View {
        AnimatedCard(delay: 0.3) {
            VStack(spacing: 16) {
                Text("Total Amount")
                    .font(EnhancedTheme.Typography.callout)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))

                Text(expense.amount, format: .currency(code: appState.currency.code))
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [categoryColor, categoryColor.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shimmerEffect()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, EnhancedTheme.Spacing.lg)
        }
    }

    // MARK: - Description Card

    private var descriptionCard: some View {
        AnimatedCard(delay: 0.4) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Description", systemImage: "text.alignleft")
                    .font(EnhancedTheme.Typography.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(expense.expenseDescription)
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Paid By Card

    private func paidByCard(_ paidBy: Participant) -> some View {
        AnimatedCard(delay: 0.5) {
            VStack(alignment: .leading, spacing: 16) {
                Label("Paid By", systemImage: "creditcard.fill")
                    .font(EnhancedTheme.Typography.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))

                HStack(spacing: 16) {
                    // Avatar
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: paidBy.avatarColor),
                                    Color(hex: paidBy.avatarColor).opacity(0.7)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                        .overlay(
                            Text(paidBy.initials)
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        )
                        .shadow(color: Color(hex: paidBy.avatarColor).opacity(0.5), radius: 15, y: 8)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(paidBy.name)
                            .font(.title3.bold())
                            .foregroundColor(Color.dynamicText(colorScheme))

                        Text("Paid the full amount")
                            .font(.caption)
                            .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    }

                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Shared With Card

    private func sharedWithCard(_ sharedWith: [Participant]) -> some View {
        AnimatedCard(delay: 0.6) {
            VStack(alignment: .leading, spacing: 16) {
                Label("Shared With", systemImage: "person.2.fill")
                    .font(EnhancedTheme.Typography.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 16) {
                    ForEach(Array(sharedWith.enumerated()), id: \.element.id) { index, participant in
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: participant.avatarColor))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Text(participant.initials)
                                        .font(.headline.bold())
                                        .foregroundColor(.white)
                                )
                                .scaleEffect(appeared ? 1 : 0)
                                .animation(
                                    .spring(response: 0.6, dampingFraction: 0.7)
                                    .delay(0.7 + Double(index) * 0.05),
                                    value: appeared
                                )

                            Text(participant.name)
                                .font(.caption.bold())
                                .foregroundColor(Color.dynamicText(colorScheme))
                                .lineLimit(1)
                        }
                    }
                }

                Divider()

                HStack {
                    Text("Each person pays:")
                        .font(.callout)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))

                    Spacer()

                    Text(expense.shareAmount, format: .currency(code: appState.currency.code))
                        .font(.title3.bold())
                        .foregroundStyle(EnhancedTheme.successGradient)
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Details Card

    private var detailsCard: some View {
        AnimatedCard(delay: 0.7) {
            VStack(spacing: 16) {
                DetailRow(
                    icon: "calendar",
                    label: "Date",
                    value: expense.createdAt.formatted(date: .long, time: .shortened)
                )

                Divider()

                DetailRow(
                    icon: "clock",
                    label: "Time Ago",
                    value: expense.createdAt.formatted(.relative(presentation: .named))
                )

                if let sharedWith = expense.sharedWithParticipants {
                    Divider()

                    DetailRow(
                        icon: "person.2.fill",
                        label: "Split Ways",
                        value: "\(sharedWith.count) people"
                    )
                }
            }
        }
    }

    private func generateShareText() -> String {
        var text = "📝 Expense: \(expense.expenseDescription)\n"
        text += "💰 Amount: \(expense.amount.formatted(.currency(code: appState.currency.code)))\n"
        text += "\(expense.category.rawValue) Category: \(expense.category.displayName)\n"

        if let paidBy = expense.paidByParticipant {
            text += "💳 Paid by: \(paidBy.name)\n"
        }

        if let sharedWith = expense.sharedWithParticipants, !sharedWith.isEmpty {
            text += "👥 Shared with: \(sharedWith.map { $0.name }.joined(separator: ", "))\n"
            text += "➗ Each pays: \(expense.shareAmount.formatted(.currency(code: appState.currency.code)))\n"
        }

        text += "\n✨ Shared from Splitor"

        return text
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(EnhancedTheme.primaryGradient)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))

                Text(value)
                    .font(.headline)
                    .foregroundColor(Color.dynamicText(colorScheme))
            }

            Spacer()
        }
    }
}

