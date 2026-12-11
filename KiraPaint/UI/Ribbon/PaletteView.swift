//
//  PaletteView.swift
//  KiraPaint
//
//  The 20-color palette. Left click sets color 1, right click and Ctrl+click
//  set color 2.
//

import SwiftUI

struct PaletteView: View {
    @Environment(DocumentState.self) private var document

    var body: some View {
        VStack(spacing: 2) {
            ForEach(Palette.rows.indices, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(Palette.rows[row]) { entry in
                        swatch(entry.color, name: entry.name)
                    }
                }
            }
            // Custom colors made with Edit colors; empty slots do nothing.
            HStack(spacing: 2) {
                ForEach(document.customColors.slots.indices, id: \.self) { index in
                    if let color = document.customColors.slots[index] {
                        swatch(color, name: "Custom color \(index + 1)")
                    } else {
                        emptySlot
                    }
                }
            }
        }
    }

    private func swatch(_ color: PixelColor, name: String) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color(color))
            .frame(width: 20, height: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Theme.border, lineWidth: 1)
            )
            .overlay(
                ClickCatcher { kind in
                    switch kind {
                    case .primary: document.colors.color1 = color
                    case .secondary: document.colors.color2 = color
                    }
                }
            )
            .help(name)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isButton)
    }

    private var emptySlot: some View {
        RoundedRectangle(cornerRadius: 4)
            .stroke(Theme.border, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
            .frame(width: 20, height: 20)
            .help("Empty custom color (use Edit colors)")
            .accessibilityHidden(true)
    }
}
