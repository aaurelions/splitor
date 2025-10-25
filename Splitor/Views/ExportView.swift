//
//  ExportView.swift
//  Splitor
//
//  Export functionality for sharing results
//

import SwiftUI

struct ExportView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]
    let totalAmount: Double
    let transactions: [DebtTransaction]

    @State private var showingShareSheet = false
    @State private var exportText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Export Options
                    GlassCard {
                        VStack(spacing: 16) {
                            Text(Localizable.string(.exportOptions, language: appState.language))
                                .font(.title2.bold())
                                .foregroundColor(Color.dynamicText(colorScheme))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Button {
                                exportAsText()
                                showingShareSheet = true
                                HapticFeedback.light()
                            } label: {
                                HStack {
                                    Image(systemName: "doc.text.fill")
                                        .font(.title3)
                                    Text(Localizable.string(.exportAsText, language: appState.language))
                                        .font(.headline)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                }
                                .padding()
                                .background(Theme.primaryBlue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }

                            Button {
                                exportAsCSV()
                                showingShareSheet = true
                                HapticFeedback.light()
                            } label: {
                                HStack {
                                    Image(systemName: "tablecells.fill")
                                        .font(.title3)
                                    Text(Localizable.string(.exportAsCSV, language: appState.language))
                                        .font(.headline)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                }
                                .padding()
                                .background(Theme.successGreen)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                    }

                    // Preview
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(Localizable.string(.preview, language: appState.language))
                                .font(.headline)
                                .foregroundColor(Color.dynamicText(colorScheme))

                            ScrollView {
                                Text(generatePreviewText(currency: appState.currency))
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(height: 200)
                            .padding(12)
                            .background(Color.dynamicSubtle(colorScheme))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
            }
            .background(Color.dynamicBackground(colorScheme).ignoresSafeArea())
            .navigationTitle(Localizable.string(.exportTitle, language: appState.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Localizable.string(.close, language: appState.language)) {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [exportText])
            }
        }
    }

    func generatePreviewText(currency: Currency) -> String {
        var text = "💸 Splitor - \(Localizable.string(.summary, language: appState.language))\n"
        text += "================================\n\n"

        text += "📊 \(Localizable.string(.summary, language: appState.language).uppercased())\n"
        text += "\(Localizable.string(.totalExpenses, language: appState.language)): \(currency.rawValue)\(String(format: "%.2f", totalAmount))\n"
        text += "\(Localizable.string(.participantsTitle, language: appState.language)): \(participants.count)\n"
        text += "\(Localizable.string(.totalTransactions, language: appState.language)): \(expenses.count)\n\n"

        text += "👥 \(Localizable.string(.participantsSection, language: appState.language).uppercased())\n"
        for participant in participants {
            text += "• \(participant.name)\n"
        }
        text += "\n"

        text += "🧾 \(Localizable.string(.expensesSection, language: appState.language).uppercased())\n"
        for expense in expenses {
            text += "[\(expense.category.rawValue)] \(expense.expenseDescription)\n"
            text += "  \(Localizable.string(.amountLabel, language: appState.language)): \(currency.rawValue)\(String(format: "%.2f", expense.amount))\n"
            if let paidBy = expense.paidByParticipant {
                text += "  \(Localizable.string(.paidBy, language: appState.language)): \(paidBy.name)\n"
            }
            if let sharedWith = expense.sharedWithParticipants {
                text += "  \(Localizable.string(.sharedWith, language: appState.language)): \(sharedWith.map { $0.name }.joined(separator: ", "))\n"
            }
            text += "\n"
        }

        if !transactions.isEmpty {
            text += "💰 \(Localizable.string(.settlementsSection, language: appState.language).uppercased())\n"
            for transaction in transactions {
                text += "\(transaction.from) → \(transaction.to): \(currency.rawValue)\(String(format: "%.2f", transaction.amount))\n"
            }
        } else {
            text += "✅ \(Localizable.string(.allSettled, language: appState.language))\n"
        }

        text += "\n================================\n"
        text += "\(Localizable.string(.generatedBySplitor, language: appState.language))\n"

        return text
    }

    private func exportAsText() {
        exportText = generatePreviewText(currency: appState.currency)
    }

    private func exportAsCSV() {
        var csv = "Category,Description,Amount,Paid By,Shared With,Date\n"

        for expense in expenses {
            let paidBy = expense.paidByParticipant?.name ?? ""
            let sharedWith = expense.sharedWithParticipants?.map { $0.name }.joined(separator: "; ") ?? ""
            let dateString = ISO8601DateFormatter().string(from: expense.createdAt)

            csv += "\(expense.category.displayName),\"\(expense.expenseDescription)\",\(expense.amount),\(paidBy),\"\(sharedWith)\",\(dateString)\n"
        }

        exportText = csv
    }
}

// Share Sheet for iOS
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
