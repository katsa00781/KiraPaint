//
//  ResizeDialog.swift
//  KiraPaint
//
//  Paint's Resize and Skew dialog (Ctrl+W). It works on the selection if
//  there is one, otherwise on the whole picture.
//

import SwiftUI

struct ResizeDialog: View {
    let canvas: CanvasModel
    @Environment(\.dismiss) private var dismiss
    @State private var settings: ResizeSettings

    init(canvas: CanvasModel) {
        self.canvas = canvas
        let size = canvas.selectionRect.map { ($0.width, $0.height) } ?? (canvas.width, canvas.height)
        _settings = State(initialValue: ResizeSettings(width: size.0, height: size.1))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Resize and Skew")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)

            GroupBox("Resize") {
                VStack(alignment: .leading, spacing: 8) {
                    Picker("By", selection: Binding(
                        get: { settings.byPercentage },
                        set: { settings.setByPercentage($0) }
                    )) {
                        Text("Percentage").tag(true)
                        Text("Pixels").tag(false)
                    }
                    .pickerStyle(.segmented)
                    numberRow("Horizontal", value: Binding(
                        get: { settings.horizontal },
                        set: { settings.setHorizontal($0) }
                    ))
                    numberRow("Vertical", value: Binding(
                        get: { settings.vertical },
                        set: { settings.setVertical($0) }
                    ))
                    Toggle("Maintain aspect ratio", isOn: $settings.maintainsAspectRatio)
                    let size = settings.targetSize
                    Text("New size: \(size.width) × \(size.height) px")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
                .padding(4)
            }

            GroupBox("Skew (degrees)") {
                VStack(alignment: .leading, spacing: 8) {
                    numberRow("Horizontal", value: Binding(
                        get: { settings.skewHorizontal },
                        set: { settings.setSkewHorizontal($0) }
                    ))
                    numberRow("Vertical", value: Binding(
                        get: { settings.skewVertical },
                        set: { settings.setSkewVertical($0) }
                    ))
                }
                .padding(4)
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("OK") {
                    apply()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 320)
        // The app is light only (ui-context.md); a sheet is its own window.
        .preferredColorScheme(.light)
    }

    private func numberRow(_ title: String, value: Binding<Int>) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            TextField(title, value: value, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
        }
    }

    private func apply() {
        guard !settings.isUnchanged else { return }
        let size = settings.targetSize
        canvas.perform(.resizeAndSkew(
            width: size.width,
            height: size.height,
            horizontal: Double(settings.skewHorizontal),
            vertical: Double(settings.skewVertical)
        ))
    }
}

#Preview {
    if let canvas = CanvasModel() {
        ResizeDialog(canvas: canvas)
    }
}
