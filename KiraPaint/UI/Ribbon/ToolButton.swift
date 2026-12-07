//
//  ToolButton.swift
//  KiraPaint
//
//  A square ribbon button for a tool. The selected tool shows an accent
//  border and a 25 % accent fill.
//

import SwiftUI

struct ToolButton: View {
    let title: String
    let systemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 20))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 36, height: 36)
                .background(isSelected ? Theme.accent.opacity(0.25) : .clear)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isSelected ? Theme.accent : .clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
