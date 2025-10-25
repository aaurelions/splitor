//
//  Theme.swift
//  Splitor
//
//  Theme configuration matching the HTML design
//

import SwiftUI

struct Theme {
    // Light Theme Colors
    static let lightBackground = Color(hex: "f3f4f6")
    static let lightCardBackground = Color(hex: "ffffff").opacity(0.75)
    static let lightText = Color(hex: "111827")
    static let lightTextMuted = Color(hex: "4b5563")
    static let lightBorder = Color.black.opacity(0.1)
    static let lightInputBackground = Color(hex: "ffffff")
    static let lightSubtleBackground = Color.black.opacity(0.05)

    // Dark Theme Colors
    static let darkBackground = Color(hex: "020617")
    static let darkCardBackground = Color(hex: "0f172a").opacity(0.6)
    static let darkText = Color(hex: "e2e8f0")
    static let darkTextMuted = Color(hex: "94a3b8")
    static let darkBorder = Color.white.opacity(0.15)
    static let darkInputBackground = Color(hex: "1e293b").opacity(0.7)
    static let darkSubtleBackground = Color.black.opacity(0.2)

    // Accent Colors
    static let primaryBlue = Color(hex: "3b82f6")
    static let dangerRed = Color(hex: "ef4444")
    static let successGreen = Color(hex: "22c55e")
    static let warningYellow = Color(hex: "f59e0b")
}

// Helper extension for hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Dynamic colors based on color scheme
extension Color {
    static func dynamicBackground(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkBackground : Theme.lightBackground
    }

    static func dynamicCard(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkCardBackground : Theme.lightCardBackground
    }

    static func dynamicText(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkText : Theme.lightText
    }

    static func dynamicTextMuted(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkTextMuted : Theme.lightTextMuted
    }

    static func dynamicBorder(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkBorder : Theme.lightBorder
    }

    static func dynamicInput(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkInputBackground : Theme.lightInputBackground
    }

    static func dynamicSubtle(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Theme.darkSubtleBackground : Theme.lightSubtleBackground
    }
}
