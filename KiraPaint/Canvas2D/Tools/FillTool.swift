//
//  FillTool.swift
//  KiraPaint
//
//  Paint's fill bucket: one click fills the connected area of the clicked
//  color with color 1 (left click) or color 2 (right click, Ctrl+click).
//  Dragging does nothing.
//

struct FillTool: Tool {
    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        context.bitmap.floodFill(from: point, color: context.color)
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {}

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {}
}
