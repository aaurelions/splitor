//
//  CustomTextFieldStyle.swift
//  Splitor
//
//  Custom text field style matching the HTML design
//

import SwiftUI

struct CustomTextFieldStyle: TextFieldStyle {
    let colorScheme: ColorScheme
    @FocusState private var isFocused: Bool

    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color.dynamicInput(colorScheme))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isFocused ? Theme.primaryBlue : Color.dynamicBorder(colorScheme), lineWidth: isFocused ? 2 : 1)
            )
            .shadow(color: isFocused ? Theme.primaryBlue.opacity(0.4) : Color.clear, radius: 3)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}
