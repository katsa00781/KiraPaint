//
//  Tool.swift
//  KiraPaint
//
//  The interface every drawing tool implements. One struct per tool.
//

/// What a tool needs to draw one stroke. `color` is the color of the mouse
/// button used: color 1 for left click, color 2 for right click and
/// Ctrl+click. Tools like the eraser also need both colors.
struct ToolContext {
    let bitmap: Bitmap
    let colors: ColorPair
    /// `true` for right click and Ctrl+click (architecture invariant 5).
    let usesColor2: Bool
    let brushSize: Int
    /// Sets color 1 (left click) or color 2 (right click, Ctrl+click) of the
    /// document; used by the color picker. Does nothing by default.
    var setColor: (PixelColor) -> Void = { _ in }

    var color: PixelColor { usesColor2 ? colors.color2 : colors.color1 }
}

/// A tool receives the mouse events of one stroke. All pixel changes must go
/// through `ToolContext.bitmap` (architecture invariant 1). The canvas wraps
/// the stroke in `beginChange()`/`endChange()`, so a tool never touches undo.
protocol Tool {
    mutating func mouseDown(at point: PixelPoint, context: ToolContext)
    mutating func mouseDragged(to point: PixelPoint, context: ToolContext)
    mutating func mouseUp(at point: PixelPoint, context: ToolContext)
}
