//
//  Localizable.swift
//  Splitor
//
//  Localization strings for the app
//

import Foundation
import SwiftUI

struct Localizable {
    enum Key: String {
        // App
        case appTitle = "app_title"
        case appSubtitle = "app_subtitle"

        // Tabs
        case homeTab = "home_tab"
        case expensesTab = "expenses_tab"
        case resultsTab = "results_tab"
        case statsTab = "stats_tab"
        case settingsTab = "settings_tab"

        // Home
        case greetingMorning = "greeting_morning"
        case greetingAfternoon = "greeting_afternoon"
        case greetingEvening = "greeting_evening"
        case manageSharedExpenses = "manage_shared_expenses"
        case quickActions = "quick_actions"
        case noParticipantsYet = "no_participants_yet"
        case addPeopleToStart = "add_people_to_start"
        case participantsCountLabel = "participants_count_label"
        case expensesCountLabel = "expenses_count_label"
        case totalLabelWithCurrency = "total_label_with_currency"
        case resetAllData = "reset_all_data"

        // Participants
        case participantsTitle = "participants_title"
        case participantPlaceholder = "participant_placeholder"
        case addBtn = "add_btn"
        case noParticipants = "no_participants"

        // Expenses
        case addExpenseTitle = "add_expense_title"
        case expenseLogTitle = "expense_log_title"
        case descriptionLabel = "description_label"
        case descriptionPlaceholder = "description_placeholder"
        case amountLabel = "amount_label"
        case amountPlaceholder = "amount_placeholder"
        case paidByLabel = "paid_by_label"
        case selectPayer = "select_payer"
        case sharedAmongLabel = "shared_among_label"
        case selectAllBtn = "select_all_btn"
        case addExpenseBtn = "add_expense_btn"
        case noExpenses = "no_expenses"
        case categoryLabel = "category_label"

        // Results
        case resultsTitle = "results_title"
        case totalExpenses = "total_expenses"
        case whoOwesWhom = "who_owes_whom"
        case allSettled = "all_settled"
        case everyonePaidFairShare = "everyone_paid_fair_share"
        case noResults = "no_results"
        case peopleLabel = "people_label"
        case settlementsLabel = "settlements_label"

        // Confirmation
        case areYouSure = "are_you_sure"
        case confirmReset = "confirm_reset"
        case confirmRemoveParticipant = "confirm_remove_participant"
        case confirmRemoveExpense = "confirm_remove_expense"
        case cancelBtn = "cancel_btn"
        case confirmBtn = "confirm_btn"
        case deleteBtn = "delete_btn"

        // Settings
        case settingsTitle = "settings_title"
        case languageLabel = "language_label"
        case themeLabel = "theme_label"
        case currencyLabel = "currency_label"
        case preferencesHeader = "preferences_header"
        case overviewHeader = "overview_header"
        case aboutHeader = "about_header"
        case dangerZoneHeader = "danger_zone_header"
        case totalParticipants = "total_participants"
        case totalExpensesCount = "total_expenses_count"
        case totalAmountLabel = "total_amount_label"
        case versionLabel = "version_label"
        case githubLabel = "github_label"
        case dangerFooter = "danger_footer"

        // Export
        case exportTitle = "export_title"
        case exportOptions = "export_options"
        case exportAsText = "export_as_text"
        case exportAsCSV = "export_as_csv"
        case preview = "preview"
        case shareResults = "share_results"

        // Export preview sections
        case summary = "summary"
        case participantsSection = "participants_section"
        case expensesSection = "expenses_section"
        case settlementsSection = "settlements_section"
        case generatedBySplitor = "generated_by_splitor"
        case totalTransactions = "total_transactions"

        // Statistics
        case statisticsTitle = "statistics_title"
        case spendingByPerson = "spending_by_person"
        case spendingByCategory = "spending_by_category"

        // General
        case done = "done"
        case edit = "edit"
        case save = "save"
        case close = "close"
        case ok = "ok"
        case errorTitle = "error_title"
        case paidBy = "paid_by"
        case sharedWith = "shared_with"
        case searchExpensesPrompt = "search_expenses_prompt"
        case allFilter = "all_filter"

        // Validation
        case enterDescription = "enter_description"
        case enterValidAmount = "enter_valid_amount"
        case selectWhoPaid = "select_who_paid"
        case selectWhoToShare = "select_who_to_share"
    }

    static func string(_ key: Key, language: AppLanguage) -> String {
        strings[language]?[key] ?? key.rawValue
    }

    private static let strings: [AppLanguage: [Key: String]] = [
        .english: [
            .appTitle: "Splitor 💸",
            .appSubtitle: "Split bills easily",

            // Tabs
            .homeTab: "Home",
            .expensesTab: "Expenses",
            .resultsTab: "Results",
            .statsTab: "Stats",
            .settingsTab: "Settings",

            // Home
            .greetingMorning: "Good Morning",
            .greetingAfternoon: "Good Afternoon",
            .greetingEvening: "Good Evening",
            .manageSharedExpenses: "Manage your shared expenses",
            .quickActions: "Quick Actions",
            .noParticipantsYet: "No Participants Yet",
            .addPeopleToStart: "Add people to start splitting expenses",
            .participantsCountLabel: "Participants",
            .expensesCountLabel: "Expenses",
            .totalLabelWithCurrency: "Total (%@)", // format with currency symbol
            .resetAllData: "Reset All Data",

            // Participants
            .participantsTitle: "👥 Participants",
            .participantPlaceholder: "Enter new name",
            .addBtn: "Add",
            .noParticipants: "Add some participants to get started!",

            // Expenses
            .addExpenseTitle: "📝 Add New Expense",
            .expenseLogTitle: "🧾 Expense Log",
            .descriptionLabel: "Description",
            .descriptionPlaceholder: "e.g., Dinner, Groceries",
            .amountLabel: "Amount",
            .amountPlaceholder: "0.00",
            .paidByLabel: "Paid By",
            .selectPayer: "Select payer",
            .sharedAmongLabel: "Shared Among",
            .selectAllBtn: "Select All / None",
            .addExpenseBtn: "Add Expense",
            .noExpenses: "No expenses added yet.",
            .categoryLabel: "Category",

            // Results
            .resultsTitle: "📊 Results",
            .totalExpenses: "Total Expenses",
            .whoOwesWhom: "Who Owes Whom",
            .allSettled: "All settled up!",
            .everyonePaidFairShare: "Everyone has paid their fair share!",
            .noResults: "Add participants and expenses to see results.",
            .peopleLabel: "People",
            .settlementsLabel: "Settlements",

            // Confirmation
            .areYouSure: "Are you sure?",
            .confirmReset: "This will delete all participants and expenses. This action cannot be undone.",
            .confirmRemoveParticipant: "This will remove the participant and all associated expenses.",
            .confirmRemoveExpense: "This will remove this expense.",
            .cancelBtn: "Cancel",
            .confirmBtn: "Confirm",
            .deleteBtn: "Delete",

            // Settings
            .settingsTitle: "Settings",
            .languageLabel: "Language",
            .themeLabel: "Theme",
            .currencyLabel: "Currency",
            .preferencesHeader: "Preferences",
            .overviewHeader: "Overview",
            .aboutHeader: "About",
            .dangerZoneHeader: "Danger Zone",
            .totalParticipants: "Total Participants",
            .totalExpensesCount: "Total Expenses",
            .totalAmountLabel: "Total Amount",
            .versionLabel: "Version",
            .githubLabel: "GitHub",
            .dangerFooter: "This will permanently delete all participants and expenses. This action cannot be undone.",

            // Export
            .exportTitle: "Export",
            .exportOptions: "Export Options",
            .exportAsText: "Share as Text",
            .exportAsCSV: "Export as CSV",
            .preview: "Preview",
            .shareResults: "Share Results",

            // Export preview sections
            .summary: "Summary",
            .participantsSection: "Participants",
            .expensesSection: "Expenses",
            .settlementsSection: "Settlements",
            .generatedBySplitor: "Generated by Splitor",
            .totalTransactions: "Total Transactions",

            // Statistics
            .statisticsTitle: "📈 Statistics",
            .spendingByPerson: "Spending by Person",
            .spendingByCategory: "Spending by Category",

            // General
            .done: "Done",
            .edit: "Edit",
            .save: "Save",
            .close: "Close",
            .ok: "OK",
            .errorTitle: "Error",
            .paidBy: "Paid by",
            .sharedWith: "Shared with",
            .searchExpensesPrompt: "Search expenses...",
            .allFilter: "All",

            // Validation
            .enterDescription: "Please enter a description",
            .enterValidAmount: "Please enter a valid amount",
            .selectWhoPaid: "Please select who paid",
            .selectWhoToShare: "Please select who to share with"
        ],
        .ukrainian: [
            .appTitle: "Splitor 💸",
            .appSubtitle: "Розділіть рахунки легко",

            // Tabs
            .homeTab: "Головна",
            .expensesTab: "Витрати",
            .resultsTab: "Результати",
            .statsTab: "Статистика",
            .settingsTab: "Налаштування",

            // Home
            .greetingMorning: "Доброго ранку",
            .greetingAfternoon: "Доброго дня",
            .greetingEvening: "Доброго вечора",
            .manageSharedExpenses: "Керуйте спільними витратами",
            .quickActions: "Швидкі дії",
            .noParticipantsYet: "Ще немає учасників",
            .addPeopleToStart: "Додайте людей, щоб розпочати розподіл витрат",
            .participantsCountLabel: "Учасники",
            .expensesCountLabel: "Витрати",
            .totalLabelWithCurrency: "Разом (%@)",
            .resetAllData: "Скинути всі дані",

            // Participants
            .participantsTitle: "👥 Учасники",
            .participantPlaceholder: "Введіть нове ім'я",
            .addBtn: "Додати",
            .noParticipants: "Додайте учасників, щоб почати!",

            // Expenses
            .addExpenseTitle: "📝 Додати нову витрату",
            .expenseLogTitle: "🧾 Журнал витрат",
            .descriptionLabel: "Опис",
            .descriptionPlaceholder: "напр., Вечеря, Продукти",
            .amountLabel: "Сума",
            .amountPlaceholder: "0.00",
            .paidByLabel: "Хто заплатив",
            .selectPayer: "Обрати платника",
            .sharedAmongLabel: "Розділити між",
            .selectAllBtn: "Обрати всіх / нікого",
            .addExpenseBtn: "Додати витрату",
            .noExpenses: "Ще не додано жодних витрат.",
            .categoryLabel: "Категорія",

            // Results
            .resultsTitle: "📊 Результати",
            .totalExpenses: "Загальні витрати",
            .whoOwesWhom: "Хто кому винен",
            .allSettled: "Все розраховано!",
            .everyonePaidFairShare: "Усі заплатили свою справедливу частку!",
            .noResults: "Додайте учасників та витрати, щоб побачити результати.",
            .peopleLabel: "Осіб",
            .settlementsLabel: "Розрахунків",

            // Confirmation
            .areYouSure: "Ви впевнені?",
            .confirmReset: "Це видалить усіх учасників та витрати. Цю дію неможливо скасувати.",
            .confirmRemoveParticipant: "Це видалить учасника та всі пов'язані з ним витрати.",
            .confirmRemoveExpense: "Це видалить цю витрату.",
            .cancelBtn: "Скасувати",
            .confirmBtn: "Підтвердити",
            .deleteBtn: "Видалити",

            // Settings
            .settingsTitle: "Налаштування",
            .languageLabel: "Мова",
            .themeLabel: "Тема",
            .currencyLabel: "Валюта",
            .preferencesHeader: "Налаштування",
            .overviewHeader: "Огляд",
            .aboutHeader: "Про застосунок",
            .dangerZoneHeader: "Небезпечна зона",
            .totalParticipants: "Усього учасників",
            .totalExpensesCount: "Усього витрат",
            .totalAmountLabel: "Загальна сума",
            .versionLabel: "Версія",
            .githubLabel: "GitHub",
            .dangerFooter: "Це назавжди видалить усіх учасників та витрати. Цю дію неможливо скасувати.",

            // Export
            .exportTitle: "Експорт",
            .exportOptions: "Параметри експорту",
            .exportAsText: "Поділитися як текст",
            .exportAsCSV: "Експортувати як CSV",
            .preview: "Попередній перегляд",
            .shareResults: "Поділитися результатами",

            // Export preview sections
            .summary: "Підсумок",
            .participantsSection: "Учасники",
            .expensesSection: "Витрати",
            .settlementsSection: "Розрахунки",
            .generatedBySplitor: "Згенеровано в Splitor",
            .totalTransactions: "Усього транзакцій",

            // Statistics
            .statisticsTitle: "📈 Статистика",
            .spendingByPerson: "Витрати за особою",
            .spendingByCategory: "Витрати за категорією",

            // General
            .done: "Готово",
            .edit: "Редагувати",
            .save: "Зберегти",
            .close: "Закрити",
            .ok: "OK",
            .errorTitle: "Помилка",
            .paidBy: "Заплатив",
            .sharedWith: "Розділено з",
            .searchExpensesPrompt: "Пошук витрат...",
            .allFilter: "Усі",

            // Validation
            .enterDescription: "Будь ласка, введіть опис",
            .enterValidAmount: "Будь ласка, введіть коректну суму",
            .selectWhoPaid: "Будь ласка, оберіть хто заплатив",
            .selectWhoToShare: "Будь ласка, оберіть з ким розділити"
        ]
    ]
}

extension View {
    func localized(_ key: Localizable.Key, language: AppLanguage) -> String {
        Localizable.string(key, language: language)
    }
}
