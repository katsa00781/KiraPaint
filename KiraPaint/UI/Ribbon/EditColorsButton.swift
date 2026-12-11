//
//  EditColorsButton.swift
//  KiraPaint
//
//  Paint's rainbow "Edit colors" button: a left click edits color 1, a right
//  click or Ctrl+click edits color 2 (architecture invariant 5).
//

import SwiftUI

struct EditColorsButton: View {
    @Environment(DocumentState.self) private var document
    /// The color being edited; the dialog is shown while it is set.
    @State private var editedSlot: ColorSlot?

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "paintpalette")
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 20))
                .frame(width: 32, height: 32)
            Text("Edit colors")
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
                .lineLimit(1)
                .fixedSize()
        }
        .contentShape(Rectangle())
        .overlay(
            ClickCatcher { kind in
                editedSlot = kind == .primary ? .color1 : .color2
            }
        )
        .help("Edit colors (left click: color 1, right click: color 2)")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Edit colors")
        .accessibilityAddTraits(.isButton)
        .sheet(item: $editedSlot) { slot in
            EditColorsDialog(slot: slot, color: color(of: slot)) { color in
                switch slot {
                case .color1: document.colors.color1 = color
                case .color2: document.colors.color2 = color
                }
                document.customColors.add(color)
            }
        }
    }

    private func color(of slot: ColorSlot) -> PixelColor {
        slot == .color1 ? document.colors.color1 : document.colors.color2
    }
}
