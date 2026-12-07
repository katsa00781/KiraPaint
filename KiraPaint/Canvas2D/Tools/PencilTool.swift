//
//  PencilTool.swift
//  KiraPaint
//
//  Freehand drawing: connects consecutive mouse points with straight lines.
//

struct PencilTool: Tool {
    private var lastPoint: PixelPoint?

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        context.bitmap.drawLine(from: point, to: point, color: context.color, size: context.brushSize)
        lastPoint = point
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        context.bitmap.drawLine(from: lastPoint ?? point, to: point, color: context.color, size: context.brushSize)
        lastPoint = point
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        mouseDragged(to: point, context: context)
        lastPoint = nil
    }
}
