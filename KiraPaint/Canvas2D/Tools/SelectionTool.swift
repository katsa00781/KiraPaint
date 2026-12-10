//
//  SelectionTool.swift
//  KiraPaint
//
//  Paint's rectangular selection: drag to select, drag inside to move; a
//  pasted picture is a selection too. The picture changes only when the
//  selection is placed (`finish`) or deleted; until then the move is shown
//  on the preview overlay.
//

struct SelectionTool: Tool {
    private var start: PixelPoint?
    private var end: PixelPoint?
    /// The selected area of the picture, inside the canvas.
    private(set) var area: PixelRect?
    /// The content, lifted from the picture by the first move.
    private var content: PixelBlock?
    /// Top-left corner of the content now; `nil` until the first move.
    private var position: PixelPoint?
    /// Offset from `position` to the mouse during a move.
    private var grab: PixelPoint?
    /// `true` for a pasted picture: it leaves no hole behind.
    private var isPasted = false
    private(set) var isComplete = false

    /// A tool that starts with nothing selected.
    init() {}

    /// A tool with `rect` already selected (Ctrl+A).
    init(selecting rect: PixelRect) {
        area = rect
    }

    /// A pasted picture, floating with its top-left corner at `origin`.
    init(pasting block: PixelBlock, at origin: PixelPoint) {
        area = PixelRect(x: origin.x, y: origin.y, width: block.width, height: block.height)
        content = block
        position = origin
        isPasted = true
    }

    var usesPreview: Bool { true }

    /// `true` once the content was lifted to be moved, and for a paste.
    var hasMoved: Bool { content != nil }

    /// The selected pixels, e.g. for the clipboard: the moved or pasted
    /// content, or else the selected area of `bitmap`.
    func selectedPixels(in bitmap: Bitmap) -> PixelBlock? {
        content ?? area.flatMap { bitmap.copyBlock($0) }
    }

    /// The selection as it is shown now: the moved content, the selected
    /// area, or the rectangle being dragged.
    var currentRect: PixelRect? {
        if let area {
            let origin = position ?? PixelPoint(x: area.x, y: area.y)
            return PixelRect(x: origin.x, y: origin.y, width: area.width, height: area.height)
        }
        guard let start, let end else { return nil }
        return Self.rect(from: start, to: end)
    }

    func dashedFrame(canvasWidth: Int) -> PixelRect? { currentRect }

    /// A press outside the selection places it; a press inside moves it.
    func finishesOnPress(at point: PixelPoint) -> Bool {
        guard area != nil, let rect = currentRect else { return false }
        return !(rect.x..<rect.maxX).contains(point.x) || !(rect.y..<rect.maxY).contains(point.y)
    }

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        guard let area else {
            start = point
            end = point
            return
        }
        if content == nil {
            content = context.bitmap.copyBlock(area)
            position = PixelPoint(x: area.x, y: area.y)
        }
        guard content != nil, let position else { return }
        grab = PixelPoint(x: point.x - position.x, y: point.y - position.y)
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        if let grab {
            position = PixelPoint(x: point.x - grab.x, y: point.y - grab.y)
        } else if area == nil {
            end = point
        }
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        mouseDragged(to: point, context: context)
        if grab != nil {
            grab = nil
            return
        }
        guard area == nil, let start else { return }
        // A click without dragging selects nothing.
        if start == point {
            isComplete = true
            return
        }
        area = Self.rect(from: start, to: point).intersection(context.bitmap.bounds)
        if area == nil { isComplete = true }
    }

    /// Places the moved content: its old place gets color 2 (the background).
    /// A paste is always placed, a selection only if it was moved.
    mutating func finish(context: ToolContext) {
        guard !isComplete else { return }
        isComplete = true
        guard let area, let content, let position,
              isPasted || position != PixelPoint(x: area.x, y: area.y)
        else { return }
        if !isPasted {
            context.bitmap.fill(rect: area, color: context.colors.color2)
        }
        context.bitmap.draw(content, at: position)
    }

    /// Paint's Delete: the selected area becomes color 2 and the selection
    /// (also a moved one) is gone; a paste is simply thrown away.
    mutating func deleteContents(context: ToolContext) {
        guard !isComplete else { return }
        isComplete = true
        guard let area, !isPasted else { return }
        context.bitmap.fill(rect: area, color: context.colors.color2)
    }

    func drawPreview(on overlay: Bitmap, context: ToolContext) {
        guard let area, let content, let position else { return }
        if !isPasted {
            overlay.fill(rect: area, color: context.colors.color2)
        }
        overlay.draw(content, at: position)
    }

    /// The rectangle with `start` and `end` as opposite corners, both included.
    private static func rect(from start: PixelPoint, to end: PixelPoint) -> PixelRect {
        let left = min(start.x, end.x), top = min(start.y, end.y)
        return PixelRect(x: left, y: top, width: abs(end.x - start.x) + 1, height: abs(end.y - start.y) + 1)
    }
}
