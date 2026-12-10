//
//  ContentView.swift
//  KiraPaint
//
//  Created by Kácsor Zsolt on 2026. 12. 04..
//

import SwiftUI

/// Main window: a white canvas top-left on the grey workspace.
/// The ribbon and status bar arrive in Phase 1.
struct ContentView: View {
    @Environment(DocumentState.self) private var document
    @State private var canvas = CanvasModel()

    var body: some View {
        VStack(spacing: 0) {
            Ribbon(canvas: canvas)
            if document.tool == .text {
                TextBar()
            }
            if let canvas {
                ScrollView([.horizontal, .vertical]) {
                    CanvasArea(model: canvas)
                }
                .background(Theme.bgBase)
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
        // Wide enough for the whole ribbon in one row, as in Paint.
        .frame(minWidth: 1240, minHeight: 300)
        // The app is light only (ui-context.md), also when the Mac uses dark mode.
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
        .environment(DocumentState())
}
