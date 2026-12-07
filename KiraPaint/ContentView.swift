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
    @State private var canvas = CanvasModel()

    var body: some View {
        VStack(spacing: 0) {
            Ribbon()
            if let canvas {
                ScrollView([.horizontal, .vertical]) {
                    CanvasArea(model: canvas)
                }
                .background(Theme.bgBase)
            } else {
                Text("The canvas could not be created.")
                    .foregroundStyle(Theme.error)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 720, minHeight: 300)
        // The app is light only (ui-context.md), also when the Mac uses dark mode.
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
        .environment(DocumentState())
}
