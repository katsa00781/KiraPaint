//
//  StatusBar.swift
//  KiraPaint
//
//  Paint's status bar: mouse position, selection size and canvas size on the
//  left, the zoom on the right.
//

import SwiftUI

struct StatusBar: View {
    let canvas: CanvasModel
    @Environment(DocumentState.self) private var document

    var body: some View {
        HStack(spacing: 16) {
            item(systemImage: "cursorarrow", help: "Mouse position") {
                canvas.cursorPoint.map { "\($0.x), \($0.y) px" } ?? ""
            }
            item(systemImage: "rectangle.dashed", help: "Selection size") {
                canvas.selectionRect.map { "\($0.width) × \($0.height) px" } ?? ""
            }
            item(systemImage: "photo", help: "Canvas size") {
                "\(canvas.width) × \(canvas.height) px"
            }
            Spacer(minLength: 0)
            zoomControls
        }
        .font(.system(size: 11))
        .foregroundStyle(Theme.textMuted)
        .padding(.horizontal, 10)
        .frame(height: 26)
        .background(Theme.bgSurface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Theme.border)
                .frame(height: 1)
        }
    }

    private func item(systemImage: String, help: String, text: () -> String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
            Text(text())
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(minWidth: 130, alignment: .leading)
        .help(help)
    }

    private var zoomControls: some View {
        HStack(spacing: 6) {
            Text(Zoom.percentText(document.zoom))
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 48, alignment: .trailing)
            Button {
                document.zoom = Zoom.zoomedOut(from: document.zoom)
            } label: {
                Image(systemName: "minus")
            }
            .buttonStyle(.borderless)
            .disabled(document.zoom <= Zoom.minimum)
            .help("Zoom out (Ctrl+PageDown)")
            Slider(value: levelIndex, in: 0...Double(Zoom.levels.count - 1), step: 1)
                .frame(width: 120)
                .help("Zoom")
            Button {
                document.zoom = Zoom.zoomedIn(from: document.zoom)
            } label: {
                Image(systemName: "plus")
            }
            .buttonStyle(.borderless)
            .disabled(document.zoom >= Zoom.maximum)
            .help("Zoom in (Ctrl+PageUp)")
        }
    }

    /// The slider moves over the zoom levels; a pinch value between levels
    /// shows at the nearest one.
    private var levelIndex: Binding<Double> {
        Binding(
            get: { Double(Zoom.nearestLevelIndex(to: document.zoom)) },
            set: { document.zoom = Zoom.levels[Int($0.rounded())] }
        )
    }
}
