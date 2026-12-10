//
//  Workspace.swift
//  KiraPaint
//
//  The grey, scrollable area around the canvas, with Paint's rulers along
//  its top and left edge when View ▸ Rulers is on.
//

import SwiftUI

struct Workspace: View {
    let canvas: CanvasModel
    @Environment(DocumentState.self) private var document
    /// How far the workspace is scrolled, for the rulers.
    @State private var scrollOffset: CGPoint = .zero

    var body: some View {
        VStack(spacing: 0) {
            if document.showsRulers {
                HStack(spacing: 0) {
                    // The corner where the two rulers meet.
                    Theme.bgSurface
                        .frame(width: Ruler.thickness, height: Ruler.thickness)
                    ruler(.horizontal)
                }
            }
            HStack(spacing: 0) {
                if document.showsRulers {
                    ruler(.vertical)
                }
                ScrollView([.horizontal, .vertical]) {
                    CanvasArea(model: canvas)
                }
                .onScrollGeometryChange(for: CGPoint.self) { geometry in
                    geometry.contentOffset
                } action: { _, offset in
                    scrollOffset = offset
                }
            }
        }
        .background(Theme.bgBase)
    }

    private func ruler(_ axis: Ruler.Axis) -> some View {
        Ruler(
            axis: axis,
            zoom: document.zoom,
            scrollOffset: axis == .horizontal ? scrollOffset.x : scrollOffset.y,
            marker: axis == .horizontal ? canvas.cursorPoint?.x : canvas.cursorPoint?.y
        )
        .overlay(alignment: axis == .horizontal ? .bottom : .trailing) {
            Rectangle()
                .fill(Theme.border)
                .frame(
                    width: axis == .vertical ? 1 : nil,
                    height: axis == .horizontal ? 1 : nil
                )
        }
    }
}

#Preview("Rulers at 200 %") {
    let document = DocumentState()
    document.showsRulers = true
    document.zoom = 2
    return Group {
        if let canvas = CanvasModel(width: 200, height: 120) {
            Workspace(canvas: canvas)
        }
    }
    .frame(width: 500, height: 320)
    .environment(document)
}
