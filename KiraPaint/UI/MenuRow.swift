//
//  MenuRow.swift
//  KiraPaint
//
//  Windows 11 Paint's thin File / Edit / View row above the ribbon. The
//  items show Paint's Ctrl shortcuts as text (the Mac menu bar has the same
//  items with Cmd shortcuts).
//

import SwiftUI

struct MenuRow: View {
    /// `nil` when the canvas could not be created; File and Edit are then off.
    let canvas: CanvasModel?
    @Environment(DocumentState.self) private var document

    var body: some View {
        @Bindable var document = document
        HStack(spacing: 2) {
            Menu("File") {
                item("New", shortcut: "Ctrl+N", .newPicture)
                item("Open…", shortcut: "Ctrl+O", .open)
                Divider()
                item("Save", shortcut: "Ctrl+S", .save)
                item("Save as…", shortcut: "Ctrl+Shift+S", .saveAs)
            }
            .disabled(canvas == nil)
            Menu("Edit") {
                item("Undo", shortcut: "Ctrl+Z", .undo)
                item("Redo", shortcut: "Ctrl+Y", .redo)
                Divider()
                item("Cut", shortcut: "Ctrl+X", .cut)
                item("Copy", shortcut: "Ctrl+C", .copy)
                item("Paste", shortcut: "Ctrl+V", .paste)
                Divider()
                item("Select all", shortcut: "Ctrl+A", .selectAll)
                item("Delete", shortcut: "Delete", .delete)
            }
            .disabled(canvas == nil)
            Menu("View") {
                Button("Zoom in (Ctrl+PageUp)") { document.zoom = Zoom.zoomedIn(from: document.zoom) }
                Button("Zoom out (Ctrl+PageDown)") { document.zoom = Zoom.zoomedOut(from: document.zoom) }
                Button("Actual size (100%)") { document.zoom = 1 }
                Divider()
                Toggle("Rulers", isOn: $document.showsRulers)
                Toggle("Gridlines", isOn: $document.showsGridlines)
                Toggle("Status bar", isOn: $document.showsStatusBar)
            }
            Spacer(minLength: 0)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize(horizontal: false, vertical: true)
        .font(.system(size: 12))
        .foregroundStyle(Theme.textPrimary)
        .padding(.horizontal, 8)
        .frame(height: 28)
        .background(Theme.bgSurface)
    }

    private func item(_ title: String, shortcut: String, _ command: CanvasCommand) -> some View {
        Button("\(title)    \(shortcut)") { canvas?.perform(command) }
    }
}
