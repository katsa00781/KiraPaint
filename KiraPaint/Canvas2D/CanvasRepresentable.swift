//
//  CanvasRepresentable.swift
//  KiraPaint
//
//  Bridges the AppKit `CanvasView` into SwiftUI.
//

import SwiftUI

struct CanvasRepresentable: NSViewRepresentable {
    let model: CanvasModel
    @Environment(DocumentState.self) private var document

    func makeNSView(context: Context) -> CanvasView {
        CanvasView(document: document, model: model)
    }

    /// Called when the model's size changes (resize handles, undo, redo),
    /// another tool is chosen (reading `document.tool` here observes it), or
    /// the colors or text style change while a text box is open.
    func updateNSView(_ nsView: CanvasView, context: Context) {
        nsView.toolSelectionChanged(to: document.tool)
        nsView.documentChanged()
        nsView.syncBoundsToPicture()
        nsView.showsGridlines = document.showsGridlines
        // The dot in the window's close button marks unsaved changes.
        nsView.window?.isDocumentEdited = document.isDirty
        nsView.needsDisplay = true
    }
}
