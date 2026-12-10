//
//  CanvasArea.swift
//  KiraPaint
//
//  The canvas with Paint's resize handles on its right edge, bottom edge and
//  bottom-right corner. While a handle is dragged a dashed outline shows the
//  new size; the canvas changes when the mouse button is released. Sizes on
//  screen follow the zoom; the canvas size itself is in picture pixels.
//

import SwiftUI

struct CanvasArea: View {
    let model: CanvasModel
    @Environment(DocumentState.self) private var document

    /// The size in picture pixels while a handle is being dragged.
    @State private var previewSize: CGSize?

    private let handleSize: CGFloat = 8

    private enum Handle {
        case right, bottom, corner

        var changesWidth: Bool { self != .bottom }
        var changesHeight: Bool { self != .right }

        var label: String {
            switch self {
            case .right: "Resize canvas width"
            case .bottom: "Resize canvas height"
            case .corner: "Resize canvas"
            }
        }
    }

    var body: some View {
        let zoom = document.zoom
        let width = CGFloat(model.width) * zoom
        let height = CGFloat(model.height) * zoom

        ZStack(alignment: .topLeading) {
            CanvasRepresentable(model: model)
                .frame(width: width, height: height)

            if let previewSize {
                Rectangle()
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .frame(width: previewSize.width * zoom, height: previewSize.height * zoom)
                    .allowsHitTesting(false)
            }

            handle(.right)
                .offset(x: width - handleSize / 2, y: height / 2 - handleSize / 2)
            handle(.bottom)
                .offset(x: width / 2 - handleSize / 2, y: height - handleSize / 2)
            handle(.corner)
                .offset(x: width - handleSize / 2, y: height - handleSize / 2)
        }
        // Room for the half of each handle that sticks out of the canvas.
        .frame(width: width + handleSize, height: height + handleSize, alignment: .topLeading)
    }

    private func handle(_ kind: Handle) -> some View {
        Rectangle()
            .fill(Theme.bgSurface)
            .overlay(Rectangle().stroke(Theme.accent, lineWidth: 1))
            .frame(width: handleSize, height: handleSize)
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onChanged { value in
                        previewSize = targetSize(for: kind, dragged: value.translation)
                    }
                    .onEnded { value in
                        let size = targetSize(for: kind, dragged: value.translation)
                        previewSize = nil
                        if model.resize(width: Int(size.width), height: Int(size.height)) {
                            document.isDirty = true
                        }
                    }
            )
            .help(kind.label)
            .accessibilityLabel(kind.label)
    }

    /// The canvas size after dragging `kind` by `dragged` screen points,
    /// within the allowed range.
    private func targetSize(for kind: Handle, dragged: CGSize) -> CGSize {
        let limit = CGFloat(Bitmap.maxDimension)
        let zoom = document.zoom
        let width = kind.changesWidth ? CGFloat(model.width) + dragged.width / zoom : CGFloat(model.width)
        let height = kind.changesHeight ? CGFloat(model.height) + dragged.height / zoom : CGFloat(model.height)
        return CGSize(
            width: min(max(width.rounded(), 1), limit),
            height: min(max(height.rounded(), 1), limit)
        )
    }
}
