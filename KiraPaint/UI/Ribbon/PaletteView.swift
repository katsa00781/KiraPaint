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
                        swatch(entry)
                    }
                }
            }
        }
    }

    private func swatch(_ entry: PaletteColor) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color(entry.color))
            .frame(width: 20, height: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Theme.border, lineWidth: 1)
            )
            .overlay(
                ClickCatcher { kind in
                    switch kind {
                    case .primary: document.colors.color1 = entry.color
                    case .secondary: document.colors.color2 = entry.color
                    }
                }
            )
            .help(entry.name)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(entry.name)
            .accessibilityAddTraits(.isButton)
    }
}
