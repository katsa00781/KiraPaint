//
//  BrushTool.swift
//  KiraPaint
//
//  Paint's plain Brush: a solid, round stroke whose diameter is the Size
//  setting. Like the pencil it connects consecutive mouse points with lines.
//

struct BrushTool: Tool {
    private var lastPoint: PixelPoint?

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        paint(from: point, to: point, context: context)
        lastPoint = point
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        paint(from: lastPoint ?? point, to: point, context: context)
        lastPoint = point
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        mouseDragged(to: point, context: context)
        lastPoint = nil
    }

    private func paint(from start: PixelPoint, to end: PixelPoint, context: ToolContext) {
        context.bitmap.drawLine(
            from: start,
            to: end,
            color: context.color,
            size: context.brushSize,
            shape: .round
        )
    }
}
