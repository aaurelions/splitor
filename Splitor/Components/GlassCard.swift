//
//  GlassCard.swift
//  Splitor
//
//  Glassmorphic card component
//

import SwiftUI

struct GlassCard<Content: View>: View {
    @Environment(\.colorScheme) var colorScheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.dynamicCard(colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.dynamicBorder(colorScheme), lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.1), radius: 10, y: 5)
    }
}
