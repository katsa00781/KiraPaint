//
//  AppCommands.swift
//  KiraPaint
//
//  The Mac menu bar's View menu items. Paint's Ctrl shortcuts are handled in
//  `CanvasView.performKeyEquivalent`.
//

import SwiftUI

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
