//
//  AppState.swift
//  Splitor
//
//  Global app state management
//

import SwiftUI
import Combine

final class AppState: ObservableObject {
    @AppStorage("selectedLanguage") var language: AppLanguage = .ukrainian {
        didSet { objectWillChange.send() }
    }

    @AppStorage("selectedTheme") var theme: AppTheme = .dark {
        didSet { objectWillChange.send() }
    }

    @AppStorage("selectedCurrency") var currency: Currency = .uah {
        didSet { objectWillChange.send() }
    }
}

enum AppLanguage: String, CaseIterable {
    case english = "en"
    case ukrainian = "ua"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .ukrainian: return "Українська"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇬🇧"
        case .ukrainian: return "🇺🇦"
        }
    }
}

enum AppTheme: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"

    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }

    var icon: String {
        switch self {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        case .system: return "circle.lefthalf.filled"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

enum Currency: String, CaseIterable {
    case uah = "₴"
    case eur = "€"
    case usd = "$"
    case gbp = "£"

    var code: String {
        switch self {
        case .uah: return "UAH"
        case .eur: return "EUR"
        case .usd: return "USD"
        case .gbp: return "GBP"
        }
    }
}
