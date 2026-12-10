//
//  SelectionTool.swift
//  KiraPaint
//
//  Paint's selection, rectangular or free-form: drag to select, drag inside
//  to move; a pasted picture is a selection too. The content can also be
//  rotated, flipped, resized and skewed. The picture changes only when the
//  selection is placed (`finish`) or deleted; until then the change is shown
//  on the preview overlay.
//

struct SelectionTool: Tool {
    private let shape: SelectionShape
    private var start: PixelPoint?
    private var end: PixelPoint?
    /// The mouse path of a free-form selection being dragged.
    private var path: [PixelPoint] = []
    /// The selected area of the picture, inside the canvas; for a free-form
    /// selection its bounding box.
    private(set) var area: PixelRect?
    /// The pixels of `area` inside a free-form selection; `nil` for a
    /// rectangle (all pixels). This is the hole the content leaves.
    private(set) var mask: PixelMask?
    /// The content, lifted from the picture by the first move or transform.
    private var content: PixelBlock?
    /// The shape of the content: `mask`, turned along with the content.
    private var contentMask: PixelMask?
    /// `true` once the content was rotated, flipped, resized or skewed.
    private var isTransformed = false
    /// Top-left corner of the content now; `nil` until the first move.
    private var position: PixelPoint?
    /// Offset from `position` to the mouse during a move.
    private var grab: PixelPoint?
    /// `true` for a pasted picture: it leaves no hole behind.
    private var isPasted = false
    private(set) var isComplete = false

    /// A tool that starts with nothing selected.
    init(shape: SelectionShape = .rectangle) {
        self.shape = shape
    }

    /// A tool with `rect` already selected (Ctrl+A).
    init(selecting rect: PixelRect) {
        shape = .rectangle
        area = rect
    }

    /// A pasted picture, floating with its top-left corner at `origin`.
    init(pasting block: PixelBlock, at origin: PixelPoint) {
        shape = .rectangle
        area = PixelRect(x: origin.x, y: origin.y, width: block.width, height: block.height)
        content = block
        position = origin
        isPasted = true
    }

    var usesPreview: Bool { true }

    /// `true` once the content was lifted to be moved, and for a paste.
    var hasMoved: Bool { content != nil }

    /// The selected pixels, e.g. for the clipboard: the moved or pasted
    /// content, or else the selected area of `bitmap`. Outside a free-form
    /// selection's shape the pixels are white.
    func selectedPixels(in bitmap: Bitmap) -> PixelBlock? {
        guard let block = content ?? area.flatMap({ bitmap.copyBlock($0) }) else { return nil }
        let shape = content == nil ? mask : contentMask
        return shape.map { block.keeping($0, outside: .white) } ?? block
    }

    /// Rotates, flips, resizes or skews the content; its top-left corner
    /// stays in place. Returns `false` and changes nothing if the transform
    /// is not possible (e.g. too large).
    mutating func transform(_ transform: ImageTransform, bitmap: Bitmap) -> Bool {
        guard !isComplete, area != nil else { return false }
        var lifted = self
        lifted.lift(from: bitmap)
        guard let content = lifted.content, let turned = content.transformed(transform) else { return false }
        var turnedMask: PixelMask?
        if let contentMask = lifted.contentMask {
            guard let newMask = contentMask.transformed(transform) else { return false }
            turnedMask = newMask
        }
        self = lifted
        self.content = turned
        self.contentMask = turnedMask
        isTransformed = true
        return true
    }

    /// Takes the content out of the picture (only once).
    private mutating func lift(from bitmap: Bitmap) {
        guard content == nil, let area else { return }
        content = bitmap.copyBlock(area)
        contentMask = mask
        position = PixelPoint(x: area.x, y: area.y)
    }

    /// The selection as it is shown now: the moved content, the selected
    /// area, or the rectangle being dragged.
    var currentRect: PixelRect? {
        if let content, let position {
            return PixelRect(x: position.x, y: position.y, width: content.width, height: content.height)
        }
        if let area { return area }
        guard shape == .rectangle, let start, let end else { return nil }
        return Self.rect(from: start, to: end)
    }

    func dashedFrame(canvasWidth: Int) -> PixelRect? { currentRect }

    /// The free-form path while it is dragged; a rectangle shows a frame.
    var dashedPath: [PixelPoint] { shape == .freeForm && area == nil ? path : [] }

    /// A press outside the selection places it; a press inside moves it.
    func finishesOnPress(at point: PixelPoint) -> Bool {
        guard area != nil, let rect = currentRect else { return false }
        return !(rect.x..<rect.maxX).contains(point.x) || !(rect.y..<rect.maxY).contains(point.y)
    }

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        guard area != nil else {
            start = point
            end = point
            path = [point]
            return
        }
        lift(from: context.bitmap)
        guard content != nil, let position else { return }
        grab = PixelPoint(x: point.x - position.x, y: point.y - position.y)
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        if let grab {
            position = PixelPoint(x: point.x - grab.x, y: point.y - grab.y)
        } else if area == nil {
            end = point
            if shape == .freeForm, path.last != point { path.append(point) }
        }
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        mouseDragged(to: point, context: context)
        if grab != nil {
            grab = nil
            return
        }
        guard area == nil, let start else { return }
        // A click without dragging selects nothing (a free-form path may
        // end where it started).
        if shape == .rectangle ? start == point : path.count <= 1 {
            isComplete = true
            return
        }
        switch shape {
        case .rectangle:
            area = Self.rect(from: start, to: point).intersection(context.bitmap.bounds)
        case .freeForm:
            // The path is closed with a straight line back to the start.
            let xs = path.map(\.x), ys = path.map(\.y)
            guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max(),
                  let box = PixelRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
                      .intersection(context.bitmap.bounds),
                  let shapeMask = Bitmap.freeFormMask(path, in: box)
            else { break }
            area = box
            mask = shapeMask
        }
        if area == nil { isComplete = true }
    }

    /// Places the moved content: its old place gets color 2 (the background).
    /// A paste is always placed, a selection only if it was moved or
    /// transformed.
    mutating func finish(context: ToolContext) {
        guard !isComplete else { return }
        isComplete = true
        guard let area, let content, let position,
              isPasted || isTransformed || position != PixelPoint(x: area.x, y: area.y)
        else { return }
        if !isPasted {
            fillHole(area, on: context.bitmap, color: context.colors.color2)
        }
        drawContent(content, at: position, on: context.bitmap)
    }

    /// Paint's Delete: the selected area becomes color 2 and the selection
    /// (also a moved one) is gone; a paste is simply thrown away.
    mutating func deleteContents(context: ToolContext) {
        guard !isComplete else { return }
        isComplete = true
        guard let area, !isPasted else { return }
        fillHole(area, on: context.bitmap, color: context.colors.color2)
    }

    func drawPreview(on overlay: Bitmap, context: ToolContext) {
        guard let area, let content, let position else { return }
        if !isPasted {
            fillHole(area, on: overlay, color: context.colors.color2)
        }
        drawContent(content, at: position, on: overlay)
    }

    /// Fills the selected pixels of `area` (only those inside a free-form shape).
    private func fillHole(_ area: PixelRect, on bitmap: Bitmap, color: PixelColor) {
        if let mask {
            bitmap.fill(mask, at: PixelPoint(x: area.x, y: area.y), color: color)
        } else {
            bitmap.fill(rect: area, color: color)
        }
    }

    /// Draws the content (only the pixels inside a free-form shape).
    private func drawContent(_ content: PixelBlock, at position: PixelPoint, on bitmap: Bitmap) {
        if let contentMask {
            bitmap.draw(content, at: position, mask: contentMask)
        } else {
            bitmap.draw(content, at: position)
        }
    }

    /// The rectangle with `start` and `end` as opposite corners, both included.
    private static func rect(from start: PixelPoint, to end: PixelPoint) -> PixelRect {
        let left = min(start.x, end.x), top = min(start.y, end.y)
        return PixelRect(x: left, y: top, width: abs(end.x - start.x) + 1, height: abs(end.y - start.y) + 1)
    }
}
