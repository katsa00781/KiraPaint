//
//  CurveTool.swift
//  KiraPaint
//
//  Paint's curve in three strokes: drag the straight line, then drag twice
//  to bend it. Only the last mouse up (or `finish`) draws into the picture.
//

struct CurveTool: Tool {
    /// What the current or next drag changes.
    private enum Stage {
        case line
        case firstBend
        case secondBend
    }

    private var stage = Stage.line
    private var start: PixelPoint?
    private var end: PixelPoint?
    private var control1: PixelPoint?
    private var control2: PixelPoint?
    private(set) var isComplete = false

    var usesPreview: Bool { true }

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        if stage == .line { start = point }
        move(to: point)
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        move(to: point)
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        move(to: point)
        switch stage {
        case .line:
            // A click without dragging starts nothing.
            if start == end {
                isComplete = true
            } else {
                stage = .firstBend
            }
        case .firstBend:
            stage = .secondBend
        case .secondBend:
            draw(on: context.bitmap, context: context)
            isComplete = true
        }
    }

    mutating func finish(context: ToolContext) {
        guard !isComplete else { return }
        draw(on: context.bitmap, context: context)
        isComplete = true
    }

    func drawPreview(on overlay: Bitmap, context: ToolContext) {
        draw(on: overlay, context: context)
    }

    /// The first bend pulls both controls, the second one only the second.
    private mutating func move(to point: PixelPoint) {
        switch stage {
        case .line:
            end = point
        case .firstBend:
            control1 = point
            control2 = point
        case .secondBend:
            control2 = point
        }
    }

    private func draw(on bitmap: Bitmap, context: ToolContext) {
        guard let start, let end, start != end else { return }
        bitmap.drawCurve(
            from: start,
            control1: control1 ?? start,
            control2: control2 ?? end,
            to: end,
            color: context.color,
            size: context.brushSize
        )
    }
}
