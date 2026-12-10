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
    /// `true` while Shift is held: shapes keep their proportions.
    var constrainsProportions = false
    /// Sets color 1 (left click) or color 2 (right click, Ctrl+click) of the
    /// document; used by the color picker. Does nothing by default.
    var setColor: (PixelColor) -> Void = { _ in }

    var color: PixelColor { usesColor2 ? colors.color2 : colors.color1 }
    /// The color of the other button, e.g. the fill color of a shape.
    var otherColor: PixelColor { usesColor2 ? colors.color1 : colors.color2 }
}

/// A tool receives the mouse events of one stroke. All pixel changes must go
/// through `ToolContext.bitmap` (architecture invariant 1). The canvas wraps
/// the stroke in `beginChange()`/`endChange()`, so a tool never touches undo.
protocol Tool {
    mutating func mouseDown(at point: PixelPoint, context: ToolContext)
    mutating func mouseDragged(to point: PixelPoint, context: ToolContext)
    mutating func mouseUp(at point: PixelPoint, context: ToolContext)

    /// `true` for tools that show a preview while dragging and write to the
    /// picture only on mouse up (architecture invariant 4).
    var usesPreview: Bool { get }
    /// Draws the preview of the stroke so far onto `overlay`, a transparent
    /// bitmap of the canvas size shown above the picture.
    func drawPreview(on overlay: Bitmap, context: ToolContext)

    /// `false` after a mouse up when the tool needs more strokes (the curve);
    /// the canvas then keeps the tool and its preview for the next press.
    var isComplete: Bool { get }
    /// Draws an unfinished multi-stroke shape into the picture as it is now.
    mutating func finish(context: ToolContext)
    /// `true` when a press at `point` after an unfinished stroke only
    /// finishes the tool instead of continuing it (outside a text box or
    /// a selection).
    func finishesOnPress(at point: PixelPoint) -> Bool
    /// The rectangle the canvas outlines with a dashed frame (a text box or
    /// a selection), or `nil`.
    func dashedFrame(canvasWidth: Int) -> PixelRect?
    /// A line the canvas draws dashed, e.g. the path of a free-form
    /// selection being dragged; empty for none.
    var dashedPath: [PixelPoint] { get }
}

extension Tool {
    var usesPreview: Bool { false }
    func drawPreview(on overlay: Bitmap, context: ToolContext) {}
    var isComplete: Bool { true }
    mutating func finish(context: ToolContext) {}
    func finishesOnPress(at point: PixelPoint) -> Bool { false }
    func dashedFrame(canvasWidth: Int) -> PixelRect? { nil }
    var dashedPath: [PixelPoint] { [] }
}
