//
//  ImageCommands.swift
//  KiraPaint
//
//  The small buttons of the Image group, one below the other as in
//  Windows 11 Paint: Crop, Resize and skew, Rotate ▾.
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
            SmallRibbonButton(title: "Resize and skew", systemImage: "arrow.up.left.and.arrow.down.right") {
                canvas?.perform(.openResizeDialog)
            }
            .disabled(canvas == nil)
            .help("Resize and skew (Ctrl+W)")
            Menu {
                rotateItem("Rotate right 90°", systemImage: "rotate.right", .rotateRight)
                rotateItem("Rotate left 90°", systemImage: "rotate.left", .rotateLeft)
                rotateItem("Rotate 180°", systemImage: "arrow.trianglehead.2.clockwise", .rotate180)
                rotateItem(
                    "Flip vertical", systemImage: "arrow.up.and.down.righttriangle.up.righttriangle.down", .flipVertical
                )
                rotateItem(
                    "Flip horizontal",
                    systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right",
                    .flipHorizontal
                )
            } label: {
                Image(systemName: "rotate.right")
                    .font(.system(size: 13))
            }
            .menuStyle(.borderlessButton)
            .frame(width: 34, height: 20)
            .disabled(canvas == nil)
            .help("Rotate or flip the selection, or the whole picture")
        }
    }

    private func rotateItem(_ title: String, systemImage: String, _ transform: ImageTransform) -> some View {
        Button {
            canvas?.perform(.transform(transform))
        } label: {
            Label(title, systemImage: systemImage)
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
