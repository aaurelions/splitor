//
//  EnhancedHomeView.swift
//  Splitor
//
//  Enhanced home view with improved UI/UX
//

import SwiftUI
import SwiftData

struct EnhancedHomeView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState

    let participants: [Participant]
    let expenses: [Expense]

    @State private var newParticipantName = ""
    @State private var showingAddExpense = false
    @State private var participantToDelete: Participant?
    @State private var showingDeleteAlert = false
    @State private var showSuccess = false
    @State private var showingResetAlert = false

    @FocusState private var focusedField: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    LazyVStack(spacing: EnhancedTheme.Spacing.lg) {
                        // Greeting card
                        greetingCard
                            .padding(.top, EnhancedTheme.Spacing.sm)

                        // Quick stats with animations
                        quickStatsGrid

                        // Participants section
                        participantsSection

                        // Quick actions
                        quickActionsSection
                    }
                    .padding()
                }
                .background(enhancedBackground)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Center title
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Text("💸")
                            .font(.title3)
                        Text("Splitor")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(Color.dynamicText(colorScheme))
                    }
                }

                // Trailing actions menu (Reset here to avoid overlapping the tab bar)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive) {
                            HapticFeedback.warning()
                            showingResetAlert = true
                        } label: {
                            Label(Localizable.string(.resetAllData, language: appState.language), systemImage: "trash.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                    .accessibilityLabel(Localizable.string(.resetAllData, language: appState.language))
                }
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
            .alert(Localizable.string(.areYouSure, language: appState.language), isPresented: $showingResetAlert) {
                Button(Localizable.string(.cancelBtn, language: appState.language), role: .cancel) {}
                Button(Localizable.string(.confirmBtn, language: appState.language), role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text(Localizable.string(.confirmReset, language: appState.language))
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(Localizable.string(.done, language: appState.language)) {
                        focusedField = false
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                focusedField = false
            }
            .sheet(isPresented: $showingAddExpense) {
                UltraAddExpenseView(participants: participants)
            }
        }
    }

    private var greetingCard: some View {
        AnimatedCard(delay: 0.1) {
            HStack {
                VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.sm) {
                    Text(greeting)
                        .font(EnhancedTheme.Typography.title3)
                        .foregroundColor(Color.dynamicText(colorScheme))

                    Text(Localizable.string(.manageSharedExpenses, language: appState.language))
                        .font(EnhancedTheme.Typography.callout)
                        .foregroundColor(Color.dynamicTextMuted(colorScheme))
                }

                Spacer()

                Text("👋")
                    .font(.system(size: 40))
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return Localizable.string(.greetingMorning, language: appState.language)
        case 12..<17: return Localizable.string(.greetingAfternoon, language: appState.language)
        default: return Localizable.string(.greetingEvening, language: appState.language)
        }
    }

    private var quickStatsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: EnhancedTheme.Spacing.md
        ) {
            AnimatedCard(delay: 0.2) {
                StatCardCompact(
                    icon: "person.2.fill",
                    value: "\(participants.count)",
                    label: Localizable.string(.participantsCountLabel, language: appState.language),
                    color: EnhancedTheme.primaryBlue
                )
            }

            AnimatedCard(delay: 0.3) {
                StatCardCompact(
                    icon: "receipt.fill",
                    value: "\(expenses.count)",
                    label: Localizable.string(.expensesCountLabel, language: appState.language),
                    color: EnhancedTheme.secondaryPurple
                )
            }

            AnimatedCard(delay: 0.4) {
                StatCardCompact(
                    icon: "dollarsign.circle.fill",
                    value: String(format: "%.0f", totalExpenses),
                    label: String(format: Localizable.string(.totalLabelWithCurrency, language: appState.language), appState.currency.rawValue),
                    color: EnhancedTheme.successGreen,
                    isFullWidth: true
                )
            }
            .gridCellColumns(2)
        }
    }

    private var participantsSection: some View {
        AnimatedCard(delay: 0.5) {
            VStack(alignment: .leading, spacing: EnhancedTheme.Spacing.md) {
                HStack {
                    Label(
                        Localizable.string(.participantsTitle, language: appState.language),
                        systemImage: "person.2.fill"
                    )
                    .font(EnhancedTheme.Typography.title3)
                    .foregroundColor(Color.dynamicText(colorScheme))

                    Spacer()

                    Text("\(participants.count)")
                        .font(EnhancedTheme.Typography.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(EnhancedTheme.primaryGradient)
                        )
                }

                if participants.isEmpty {
                    EmptyStateView(
                        icon: "person.crop.circle.badge.plus",
                        title: Localizable.string(.noParticipantsYet, language: appState.language),
                        description: Localizable.string(.addPeopleToStart, language: appState.language)
                    )
                } else {
                    participantsGrid
                }

                Divider()
                    .padding(.vertical, EnhancedTheme.Spacing.sm)

                addParticipantForm
            }
        }
    }

    private var participantsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 80))],
            spacing: EnhancedTheme.Spacing.md
        ) {
            ForEach(Array(participants.enumerated()), id: \.element.id) { index, participant in
                EnhancedParticipantAvatar(
                    participant: participant,
                    index: index
                ) {
                    participantToDelete = participant
                    showingDeleteAlert = true
                    HapticFeedback.warning()
                }
            }
        }
    }

    private var addParticipantForm: some View {
        HStack(spacing: EnhancedTheme.Spacing.sm) {
            HStack {
                Image(systemName: "person.badge.plus")
                    .foregroundColor(EnhancedTheme.primaryBlue)

                TextField(
                    Localizable.string(.participantPlaceholder, language: appState.language),
                    text: $newParticipantName
                )
                .textFieldStyle(.plain)
                .focused($focusedField)
                .submitLabel(.done)
                .onSubmit {
                    addParticipant()
                }
            }
            .padding(EnhancedTheme.Spacing.sm)
            .background(Color.dynamicInput(colorScheme))
            .cornerRadius(EnhancedTheme.CornerRadius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: EnhancedTheme.CornerRadius.sm)
                    .stroke(EnhancedTheme.primaryBlue.opacity(0.3), lineWidth: 1)
            )

            Button {
                addParticipant()
            } label: {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(EnhancedTheme.primaryGradient)
                    .accessibilityLabel(Localizable.string(.addBtn, language: appState.language))
            }
            .disabled(newParticipantName.trimmingCharacters(in: .whitespaces).isEmpty)
            .pressAnimation()
        }
    }

    private var quickActionsSection: some View {
        AnimatedCard(delay: 0.6) {
            VStack(spacing: EnhancedTheme.Spacing.md) {
                HStack {
                    Text(Localizable.string(.quickActions, language: appState.language))
                        .font(EnhancedTheme.Typography.title3)
                        .foregroundColor(Color.dynamicText(colorScheme))
                    Spacer()
                }

                PrimaryActionButton(
                    title: Localizable.string(.addExpenseBtn, language: appState.language),
                    icon: "plus.circle.fill"
                ) {
                    showingAddExpense = true
                }
                .disabled(participants.isEmpty)
            }
        }
    }

    private var enhancedBackground: some View {
        ZStack {
            Color.dynamicBackground(colorScheme)
                .ignoresSafeArea()

            // Animated gradient orbs
            GeometryReader { geometry in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                EnhancedTheme.primaryBlue.opacity(colorScheme == .dark ? 0.15 : 0.08),
                                Color.clear
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 300
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: -100, y: -100)
                    .blur(radius: 60)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                EnhancedTheme.secondaryPurple.opacity(colorScheme == .dark ? 0.15 : 0.08),
                                Color.clear
                            ],
                            center: .bottomTrailing,
                            startRadius: 0,
                            endRadius: 300
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: geometry.size.width - 300, y: geometry.size.height - 300)
                    .blur(radius: 60)
            }
        }
    }

    private var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private func addParticipant() {
        let trimmedName = newParticipantName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty, !participants.contains(where: { $0.name == trimmedName }) else {
            HapticFeedback.error()
            return
        }

        let participant = Participant(name: trimmedName, colorIndex: participants.count)
        modelContext.insert(participant)
        try? modelContext.save()

        newParticipantName = ""
        focusedField = false
        HapticFeedback.success()

        withAnimation {
            showSuccess = true
        }
    }

    private func deleteParticipant(_ participant: Participant) {
        modelContext.delete(participant)
        try? modelContext.save()
        HapticFeedback.success()
    }

    private func resetAllData() {
        for expense in expenses {
            modelContext.delete(expense)
        }
        for participant in participants {
            modelContext.delete(participant)
        }
        try? modelContext.save()
        HapticFeedback.success()
    }
}

// MARK: - Supporting Views

struct StatCardCompact: View {
    @Environment(\.colorScheme) var colorScheme
    let icon: String
    let value: String
    let label: String
    let color: Color
    var isFullWidth: Bool = false

    var body: some View {
        HStack(spacing: EnhancedTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: isFullWidth ? 32 : 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(color.opacity(0.1))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(isFullWidth ? .system(size: 28, weight: .bold) : EnhancedTheme.Typography.title2)
                    .foregroundColor(Color.dynamicText(colorScheme))

                Text(label)
                    .font(EnhancedTheme.Typography.caption)
                    .foregroundColor(Color.dynamicTextMuted(colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            if !isFullWidth {
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: isFullWidth ? .infinity : nil, alignment: .leading)
    }
}

struct EnhancedParticipantAvatar: View {
    @Environment(\.colorScheme) var colorScheme
    let participant: Participant
    let index: Int
    let onDelete: () -> Void

    @State private var isPressed = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: EnhancedTheme.Spacing.sm) {
            ZStack(alignment: .topTrailing) {
                // Avatar with glow
                Circle()
                    .fill(Color(hex: participant.avatarColor))
                    .frame(width: 70, height: 70)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.5), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .overlay(
                        Text(participant.initials)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .shadow(color: Color(hex: participant.avatarColor).opacity(0.5), radius: 15, y: 8)
                    .scaleEffect(isPressed ? 0.9 : 1.0)
                    .scaleEffect(appeared ? 1 : 0)
                    .rotation3DEffect(
                        .degrees(appeared ? 0 : 180),
                        axis: (x: 0, y: 1, z: 0)
                    )

                // Delete button
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(EnhancedTheme.dangerRed)
                                .frame(width: 24, height: 24)
                        )
                }
                .offset(x: 8, y: -8)
                .opacity(appeared ? 1 : 0)
            }

            Text(participant.name)
                .font(EnhancedTheme.Typography.caption.bold())
                .foregroundColor(Color.dynamicText(colorScheme))
                .lineLimit(1)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(
                .spring(response: 0.6, dampingFraction: 0.7)
                .delay(Double(index) * 0.05)
            ) {
                appeared = true
            }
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
