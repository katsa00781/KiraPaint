//
//  AppCommands.swift
//  KiraPaint
//
//  The Mac menu bar's File, Edit and View items. They use the Mac's Cmd
//  shortcuts; Paint's Ctrl shortcuts are handled in
//  `CanvasView.performKeyEquivalent`. The standard Cut, Copy, Paste, Select
//  All and Delete items stay (so they also work in text fields) and reach
//  the canvas through the responder chain.
//

import SwiftUI

extension FocusedValues {
    /// The picture of the focused window, for the menu bar commands.
    @Entry var canvas: CanvasModel?
}

struct FileCommands: Commands {
    @FocusedValue(\.canvas) private var canvas

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New") { canvas?.perform(.newPicture) }
                .keyboardShortcut("n")
            Button("Open…") { canvas?.perform(.open) }
                .keyboardShortcut("o")
        }
        CommandGroup(replacing: .saveItem) {
            Button("Save") { canvas?.perform(.save) }
                .keyboardShortcut("s")
            Button("Save As…") { canvas?.perform(.saveAs) }
                .keyboardShortcut("s", modifiers: [.command, .shift])
        }
    }
}

struct EditCommands: Commands {
    @FocusedValue(\.canvas) private var canvas

    var body: some Commands {
        CommandGroup(replacing: .undoRedo) {
            Button("Undo") { canvas?.perform(.undo) }
                .keyboardShortcut("z")
            Button("Redo") { canvas?.perform(.redo) }
                .keyboardShortcut("z", modifiers: [.command, .shift])
        }
    }
}

struct ViewCommands: Commands {
    let document: DocumentState

    var body: some Commands {
        CommandGroup(before: .toolbar) {
            Button("Zoom In") { document.zoom = Zoom.zoomedIn(from: document.zoom) }
                .disabled(document.zoom >= Zoom.maximum)
            Button("Zoom Out") { document.zoom = Zoom.zoomedOut(from: document.zoom) }
                .disabled(document.zoom <= Zoom.minimum)
            Button("Actual Size") { document.zoom = 1 }
            Divider()
            Toggle("Rulers", isOn: Bindable(document).showsRulers)
            Toggle("Gridlines", isOn: Bindable(document).showsGridlines)
            Toggle("Status Bar", isOn: Bindable(document).showsStatusBar)
            Divider()
        }
    }
}
