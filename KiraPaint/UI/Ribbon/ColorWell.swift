//
//  ColorWell.swift
//  KiraPaint
//
//  Shows color 1 and color 2. Color 1 is marked with the accent border.
//

import SwiftUI

struct ColorWell: View {
    let title: String
    let color: PixelColor
    let isPrimary: Bool

    var body: some View {
        VStack(spacing: 2) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(color))
                .frame(width: 32, height: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isPrimary ? Theme.accent : Theme.border, lineWidth: isPrimary ? 2 : 1)
                )
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
                .lineLimit(1)
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }
}
