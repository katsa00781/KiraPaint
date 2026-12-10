//
//  ImageCommands.swift
//  KiraPaint
//
//  The small buttons of the Image group, one below the other as in
//  Windows 11 Paint: Crop (more are added with their units).
//

import SwiftUI

struct ImageCommands: View {
    /// `nil` when the canvas could not be created; the buttons are then off.
    let canvas: CanvasModel?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            SmallRibbonButton(title: "Crop", systemImage: "crop") {
                canvas?.perform(.crop)
            }
            .disabled(canvas?.hasSelection != true)
            .help("Crop to the selection (Ctrl+Shift+X)")
        }
    }
}

/// A small icon button with its title next to it, for commands (not tools).
struct SmallRibbonButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.system(size: 13))
                .frame(width: 20, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.textPrimary)
        .accessibilityLabel(title)
    }
}
