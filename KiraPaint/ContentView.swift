//
//  ContentView.swift
//  KiraPaint
//
//  Created by Kácsor Zsolt on 2026. 12. 04..
//

import SwiftUI

/// Main window: the ribbon, the workspace with the canvas, the status bar.
struct ContentView: View {
    @Environment(DocumentState.self) private var document
    @State private var canvas = CanvasModel()

    var body: some View {
        VStack(spacing: 0) {
            MenuRow(canvas: canvas)
            Ribbon(canvas: canvas)
            if document.tool == .text {
                TextBar()
            }
            if let canvas {
                Workspace(canvas: canvas)
                    .sheet(isPresented: Bindable(canvas).showsResizeDialog) {
                        ResizeDialog(canvas: canvas)
                    }
                if document.showsStatusBar {
                    StatusBar(canvas: canvas)
                }
            } else {
                Text("The canvas could not be created.")
                    .foregroundStyle(Theme.error)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(document.windowTitle)
        .focusedSceneValue(\.canvas, canvas)
        // Wide enough for the whole ribbon in one row, as in Paint.
        .frame(minWidth: 1320, minHeight: 300)
        // The app is light only (ui-context.md), also when the Mac uses dark mode.
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
        .environment(DocumentState())
}
