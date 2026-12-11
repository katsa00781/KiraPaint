//
//  EditColorsDialog.swift
//  KiraPaint
//
//  Paint's Edit colors dialog: pick any color for color 1 or color 2 in a
//  color field with a brightness slider, or type RGB or hex values.
//

import SwiftUI

/// Which of the two colors the dialog edits.
enum ColorSlot: String, Identifiable {
    case color1
    case color2

    var id: String { rawValue }

    var title: String {
        switch self {
        case .color1: "Color 1"
        case .color2: "Color 2"
        }
    }
}

struct EditColorsDialog: View {
    let slot: ColorSlot
    /// Called with the new color when OK is pressed.
    let onDone: (PixelColor) -> Void

    @Environment(\.dismiss) private var dismiss
    private let originalColor: PixelColor
    @State private var editor: ColorEditor
    @State private var hexText: String

    private let fieldSize = CGSize(width: 260, height: 180)

    init(slot: ColorSlot, color: PixelColor, onDone: @escaping (PixelColor) -> Void) {
        self.slot = slot
        self.onDone = onDone
        originalColor = color
        let editor = ColorEditor(color: color)
        _editor = State(initialValue: editor)
        _hexText = State(initialValue: editor.hex)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Edit colors – \(slot.title)")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    colorField
                    HStack {
                        Image(systemName: "sun.min")
                        Slider(value: Binding(
                            get: { editor.brightness },
                            set: { editor.setBrightness($0) }
                        ), in: 0...1)
                        Image(systemName: "sun.max.fill")
                    }
                    .foregroundStyle(Theme.textMuted)
                    .frame(width: fieldSize.width)
                    .help("Brightness")
                }

                VStack(alignment: .leading, spacing: 8) {
                    preview
                    numberRow("Red", value: Int(editor.color.r)) { editor.setRed($0) }
                    numberRow("Green", value: Int(editor.color.g)) { editor.setGreen($0) }
                    numberRow("Blue", value: Int(editor.color.b)) { editor.setBlue($0) }
                    HStack {
                        Text("Hex")
                        Spacer()
                        TextField("Hex", text: $hexText)
                            .labelsHidden()
                            .frame(width: 80)
                            .onSubmit { editor.setHex(hexText) }
                            .onChange(of: hexText) { _, text in editor.setHex(text) }
                    }
                    .foregroundStyle(Theme.textPrimary)
                }
                .frame(width: 150)
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("OK") {
                    onDone(editor.color)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        // Typing in the RGB fields or dragging changes the hex text too.
        .onChange(of: editor.color) { _, _ in
            if hexText.uppercased() != editor.hex { hexText = editor.hex }
        }
        // The app is light only (ui-context.md); a sheet is its own window.
        .preferredColorScheme(.light)
    }

    /// Hue from left to right, saturation from top (full) to bottom (none),
    /// shown at full brightness as in Paint; the circle marks the color.
    private var colorField: some View {
        let hues = stride(from: 0.0, through: 1.0, by: 1.0 / 6).map { Color(hue: $0, saturation: 1, brightness: 1) }
        return ZStack(alignment: .topLeading) {
            LinearGradient(colors: hues, startPoint: .leading, endPoint: .trailing)
            LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom)
            Circle()
                .stroke(Color.black, lineWidth: 1.5)
                .background(Circle().stroke(Color.white, lineWidth: 3))
                .frame(width: 12, height: 12)
                .offset(
                    x: editor.hue * fieldSize.width - 6,
                    y: (1 - editor.saturation) * fieldSize.height - 6
                )
                .allowsHitTesting(false)
        }
        .frame(width: fieldSize.width, height: fieldSize.height)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    editor.pick(
                        fieldX: value.location.x / fieldSize.width,
                        y: value.location.y / fieldSize.height
                    )
                    // Picking in the field of a black color should show it.
                    if editor.brightness == 0 { editor.setBrightness(1) }
                }
        )
        .accessibilityLabel("Color field")
    }

    /// The new color next to the current one.
    private var preview: some View {
        HStack(spacing: 0) {
            VStack(spacing: 2) {
                Rectangle().fill(Color(editor.color)).frame(height: 36)
                Text("New").font(.system(size: 10))
            }
            VStack(spacing: 2) {
                Rectangle().fill(Color(originalColor)).frame(height: 36)
                Text("Current").font(.system(size: 10))
            }
        }
        .foregroundStyle(Theme.textMuted)
        .overlay(alignment: .top) {
            Rectangle().stroke(Theme.border, lineWidth: 1).frame(height: 36)
        }
    }

    private func numberRow(_ title: String, value: Int, set: @escaping (Int) -> Void) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField(title, value: Binding(get: { value }, set: set), format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 60)
        }
        .foregroundStyle(Theme.textPrimary)
    }
}

#Preview {
    EditColorsDialog(slot: .color1, color: PixelColor(r: 0, g: 162, b: 232)) { _ in }
}
