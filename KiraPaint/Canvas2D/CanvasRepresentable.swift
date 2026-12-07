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

    /// Called when the model's size changes (resize handles, undo, redo) or
    /// another tool is chosen (reading `document.tool` here observes it).
    func updateNSView(_ nsView: CanvasView, context: Context) {
        nsView.toolSelectionChanged(to: document.tool)
        nsView.needsDisplay = true
    }
}
