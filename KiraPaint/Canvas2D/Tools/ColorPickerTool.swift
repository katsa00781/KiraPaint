//
//  ColorPickerTool.swift
//  KiraPaint
//
//  Paint's color picker (eyedropper): a click sets color 1 (left) or color 2
//  (right click, Ctrl+click) to the color of the clicked pixel. It reads the
//  bitmap only, so it adds no undo step.
//

struct ColorPickerTool: Tool {
    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        guard let picked = context.bitmap.pixel(x: point.x, y: point.y) else { return }
        context.setColor(picked)
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {}

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {}
}
