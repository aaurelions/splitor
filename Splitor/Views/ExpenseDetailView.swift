//
//  ExpenseDetailView.swift
//  Splitor
//
//  Detailed view of an expense with preview
//

import SwiftUI

struct ExpenseDetailView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    let expense: Expense

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Category Badge
                    VStack(spacing: 12) {
                        Text(expense.category.rawValue)
                            .font(.system(size: 80))

                        Text(expense.category.displayName)
                            .font(.title3.bold())
                            .foregroundColor(Color.dynamicText(colorScheme))
                    }
                    .padding()

                    // Amount Card
                    GlassCard {
                        VStack(spacing: 8) {
                            Text("Total Amount")
                                .font(.subheadline)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))

                            Text(expense.amount, format: .currency(code: appState.currency.code))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(Theme.primaryBlue)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Description
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Description", systemImage: "text.alignleft")
                                .font(.headline)
                                .foregroundColor(Color.dynamicText(colorScheme))

                            Text(expense.expenseDescription)
                                .font(.body)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                .lineLimit(4)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Paid By
                    if let paidBy = expense.paidByParticipant {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Paid By", systemImage: "creditcard.fill")
                                    .font(.headline)
                                    .foregroundColor(Color.dynamicText(colorScheme))

                                HStack {
                                    Circle()
                                        .fill(Color(hex: paidBy.avatarColor))
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Text(paidBy.initials)
                                                .font(.headline.bold())
                                                .foregroundColor(.white)
                                        )

                                    Text(paidBy.name)
                                        .font(.title3.bold())
                                        .foregroundColor(Color.dynamicText(colorScheme))
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Shared With
                    if let sharedWith = expense.sharedWithParticipants, !sharedWith.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Shared With", systemImage: "person.2.fill")
                                    .font(.headline)
                                    .foregroundColor(Color.dynamicText(colorScheme))

                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 12) {
                                    ForEach(sharedWith) { participant in
                                        VStack(spacing: 6) {
                                            Circle()
                                                .fill(Color(hex: participant.avatarColor))
                                                .frame(width: 50, height: 50)
                                                .overlay(
                                                    Text(participant.initials)
                                                        .font(.headline.bold())
                                                        .foregroundColor(.white)
                                                )

                                            Text(participant.name)
                                                .font(.caption2.bold())
                                                .foregroundColor(Color.dynamicText(colorScheme))
                                                .lineLimit(1)
                                        }
                                    }
                                }

                                Divider()
                                    .padding(.vertical, 4)

                                HStack {
                                    Text("Each person pays:")
                                        .font(.subheadline)
                                        .foregroundColor(Color.dynamicTextMuted(colorScheme))

                                    Spacer()

                                    Text(expense.shareAmount, format: .currency(code: appState.currency.code))
                                        .font(.headline.bold())
                                        .foregroundColor(Theme.successGreen)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Date
                    GlassCard {
                        HStack {
                            Label("Date", systemImage: "calendar")
                                .font(.headline)
                                .foregroundColor(Color.dynamicText(colorScheme))

                            Spacer()

                            Text(expense.createdAt, style: .date)
                                .font(.body)
                                .foregroundColor(Color.dynamicTextMuted(colorScheme))
                        }
                    }
                }
                .padding()
            }
            .background(Color.dynamicBackground(colorScheme).ignoresSafeArea())
            .navigationTitle("Expense Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(Localizable.string(.done, language: appState.language)) {
                        dismiss()
                    }
                }
            }
        }
    }
}

