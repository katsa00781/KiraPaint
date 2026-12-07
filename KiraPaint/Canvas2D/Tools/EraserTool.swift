//
//  EraserTool.swift
//  KiraPaint
//
//  Paint's eraser. Left button: paints color 2 over everything it touches.
//  Right button (and Ctrl+click), the "color eraser": replaces only pixels
//  of exactly color 1 with color 2.
//

struct EraserTool: Tool {
    private var lastPoint: PixelPoint?

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        erase(from: point, to: point, context: context)
        lastPoint = point
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        erase(from: lastPoint ?? point, to: point, context: context)
        lastPoint = point
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        mouseDragged(to: point, context: context)
        lastPoint = nil
    }

    private func erase(from start: PixelPoint, to end: PixelPoint, context: ToolContext) {
        context.bitmap.drawLine(
            from: start,
            to: end,
            color: context.colors.color2,
            size: context.brushSize,
            replacing: context.usesColor2 ? context.colors.color1 : nil
        )
    }
}
