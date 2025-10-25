//
//  HomeView.swift
//  Splitor
//
//  Home screen with participants and add expense form
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var newParticipantName = ""
    @State private var showingAddExpense = false
    @State private var participantToDelete: Participant?
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerView

                    // Participants Card
                    participantsCard

                    // Quick Stats Card
                    quickStatsCard

                    // Add Expense Button
                    addExpenseButton
                }
                .padding()
            }
            .background(backgroundGradient)
            .navigationTitle(Localizable.string(.appTitle, language: appState.language))
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView(participants: participants)
            }
            .alert(Localizable.string(.areYouSure, language: appState.language), isPresented: $showingDeleteAlert, presenting: participantToDelete) { participant in
                Button(Localizable.string(.cancelBtn, language: appState.language), role: .cancel) {
                    participantToDelete = nil
                }
                Button(Localizable.string(.deleteBtn, language: appState.language), role: .destructive) {
                    deleteParticipant(participant)
                }
            } message: { _ in
                Text(Localizable.string(.confirmRemoveParticipant, language: appState.language))
            }
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(Localizable.string(.appTitle, language: appState.language))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Text(Localizable.string(.appSubtitle, language: appState.language))
                        .font(.subheadline)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }
                Spacer()
            }
        }
    }

    private var participantsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text(Localizable.string(.participantsTitle, language: appState.language))
                    .font(.title2.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))

                if participants.isEmpty {
                    emptyParticipantsView
                } else {
                    participantsGrid
                }

                addParticipantForm
            }
        }
    }

    private var emptyParticipantsView: some View {
        Text(Localizable.string(.noParticipants, language: appState.language))
            .font(.subheadline)
            .foregroundColor(Color.dynamicTextMuted(colorScheme))
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
    }

    private var participantsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 12) {
            ForEach(participants) { participant in
                ParticipantAvatarView(participant: participant) {
                    participantToDelete = participant
                    showingDeleteAlert = true
                    HapticFeedback.warning()
                }
            }
        }
    }

    private var addParticipantForm: some View {
        HStack {
            TextField(Localizable.string(.participantPlaceholder, language: appState.language), text: $newParticipantName)
                .textFieldStyle(CustomTextFieldStyle(colorScheme: colorScheme))

            Button(action: addParticipant) {
                Label(Localizable.string(.addBtn, language: appState.language), systemImage: "person.badge.plus")
                    .font(.subheadline.bold())
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(newParticipantName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private var quickStatsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Overview")
                    .font(.title3.bold())
                    .foregroundColor(Color.dynamicText(colorScheme))

                HStack(spacing: 20) {
                    StatItemView(
                        title: "Participants",
                        value: "\(participants.count)",
                        icon: "person.2.fill",
                        color: Theme.primaryBlue
                    )

                    Divider()

                    StatItemView(
                        title: "Expenses",
                        value: "\(expenses.count)",
                        icon: "receipt.fill",
                        color: Theme.dangerRed
                    )

                    Divider()

                    StatItemView(
                        title: "Total",
                        value: String(format: "%@%.0f", appState.currency.rawValue, expenses.reduce(0) { $0 + $1.amount }),
                        icon: "dollarsign.circle.fill",
                        color: Theme.successGreen
                    )
                }
            }
        }
    }

    private var addExpenseButton: some View {
        Button {
            showingAddExpense = true
            HapticFeedback.light()
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                Text(Localizable.string(.addExpenseBtn, language: appState.language))
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Theme.primaryBlue)
            .foregroundColor(.white)
            .cornerRadius(16)
            .shadow(color: Theme.primaryBlue.opacity(0.3), radius: 10, y: 5)
        }
        .disabled(participants.isEmpty)
    }

    private var backgroundGradient: some View {
        ZStack {
            Color.dynamicBackground(colorScheme)
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Theme.primaryBlue.opacity(colorScheme == .dark ? 0.25 : 0.1),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Theme.dangerRed.opacity(colorScheme == .dark ? 0.25 : 0.1),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()
        }
    }

    private func addParticipant() {
        let trimmedName = newParticipantName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty, !participants.contains(where: { $0.name == trimmedName }) else { return }

        let participant = Participant(name: trimmedName, colorIndex: participants.count)
        modelContext.insert(participant)
        try? modelContext.save()

        newParticipantName = ""
        HapticFeedback.success()
    }

    private func deleteParticipant(_ participant: Participant) {
        modelContext.delete(participant)
        try? modelContext.save()
        HapticFeedback.success()
    }
}

// MARK: - Supporting Views

struct ParticipantAvatarView: View {
    let participant: Participant
    let onDelete: () -> Void

    @State private var isPressed = false

    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: participant.avatarColor),
                                Color(hex: participant.avatarColor).opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(participant.initials)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    )
                    .scaleEffect(isPressed ? 0.9 : 1.0)

                Button {
                    onDelete()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                        .background(Circle().fill(Color.white))
                }
                .offset(x: 5, y: -5)
            }

            Text(participant.name)
                .font(.caption.bold())
                .foregroundColor(Color.dynamicText(.light))
                .lineLimit(1)
        }
        .onLongPressGesture(minimumDuration: 0.1) {
            withAnimation(.spring(response: 0.3)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3)) {
                    isPressed = false
                }
            }
        }
    }
}

struct StatItemView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3.bold())
                .foregroundColor(Color.dynamicText(.light))

            Text(title)
                .font(.caption)
                .foregroundColor(Color.dynamicTextMuted(.light))
        }
        .frame(maxWidth: .infinity)
    }
}
