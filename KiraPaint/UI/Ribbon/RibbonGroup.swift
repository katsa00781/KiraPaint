//
//  RibbonGroup.swift
//  KiraPaint
//
//  One ribbon group: its controls with the group label underneath.
//

import SwiftUI

struct RibbonGroup<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 4) {
            content
                .frame(maxHeight: .infinity)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Theme.border, lineWidth: 1)
        )
    }
}
