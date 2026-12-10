//
//  ShapeTool.swift
//  KiraPaint
//
//  Paint's line, rectangle, ellipse, triangle, arrow and star. Dragging only shows a preview; the
//  shape is drawn into the picture on mouse up. Left drag outlines with
//  color 1 and fills with color 2, right drag the other way round.
//

struct ShapeTool: Tool {
    let kind: ShapeKind
    let outline: ShapeOutline
    let fill: ShapeFill

    private var start: PixelPoint?
    private var end: PixelPoint?

    init(kind: ShapeKind, outline: ShapeOutline, fill: ShapeFill) {
        self.kind = kind
        self.outline = outline
        self.fill = fill
    }

    var usesPreview: Bool { true }

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        start = point
        end = point
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        end = point
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        end = point
        draw(on: context.bitmap, context: context)
        start = nil
        end = nil
    }

    func drawPreview(on overlay: Bitmap, context: ToolContext) {
        draw(on: overlay, context: context)
    }

    // MARK: - Drawing

    /// A click without dragging draws nothing.
    private func draw(on bitmap: Bitmap, context: ToolContext) {
        guard let start, let end, start != end else { return }
        let outlineColor = outline == .solid ? context.color : nil
        let fillColor = fill == .solid ? context.otherColor : nil

        switch kind {
        case .line:
            let lineEnd = context.constrainsProportions ? Self.snapped(end, from: start) : end
            bitmap.drawLine(from: start, to: lineEnd, color: context.color, size: context.brushSize, shape: .round)
        case .rectangle:
            let box = Self.box(from: start, to: end, square: context.constrainsProportions)
            bitmap.drawRectangle(in: box, outline: outlineColor, fill: fillColor, thickness: context.brushSize)
        case .ellipse:
            let box = Self.box(from: start, to: end, square: context.constrainsProportions)
            bitmap.drawEllipse(in: box, outline: outlineColor, fill: fillColor, thickness: context.brushSize)
        case .triangle:
            drawPolygon(.triangle, on: bitmap, outline: outlineColor, fill: fillColor, context: context)
        case .arrow(let direction):
            drawPolygon(.arrow(direction), on: bitmap, outline: outlineColor, fill: fillColor, context: context)
        case .star:
            drawPolygon(.star, on: bitmap, outline: outlineColor, fill: fillColor, context: context)
        }
    }

    /// Polygon outlines are centered on the edges, so the vertices are moved
    /// in by half the thickness to keep the outline inside the box.
    private func drawPolygon(
        _ shape: PolygonShape,
        on bitmap: Bitmap,
        outline: PixelColor?,
        fill: PixelColor?,
        context: ToolContext
    ) {
        guard let start, let end else { return }
        let box = Self.box(from: start, to: end, square: context.constrainsProportions)
        let inset = outline == nil ? box : box.inset(by: max(context.brushSize, 1) / 2)
        let vertices = shape.vertices(in: inset.isEmpty ? box : inset)
        bitmap.drawPolygon(vertices, outline: outline, fill: fill, thickness: context.brushSize)
    }

    /// The box between the two points, both included. With `square` its
    /// side is the shorter side, measured from `start` towards `end`.
    static func box(from start: PixelPoint, to end: PixelPoint, square: Bool) -> PixelRect {
        var dx = end.x - start.x
        var dy = end.y - start.y
        if square {
            let side = min(abs(dx), abs(dy))
            dx = dx < 0 ? -side : side
            dy = dy < 0 ? -side : side
        }
        return PixelRect(x: min(start.x, start.x + dx), y: min(start.y, start.y + dy), width: abs(dx) + 1, height: abs(dy) + 1)
    }

    /// `end` moved so the line from `start` is horizontal, vertical or at 45°,
    /// whichever direction is closest.
    static func snapped(_ end: PixelPoint, from start: PixelPoint) -> PixelPoint {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let tan22_5 = 0.4142
        if Double(abs(dy)) <= Double(abs(dx)) * tan22_5 {
            return PixelPoint(x: end.x, y: start.y)
        }
        if Double(abs(dx)) <= Double(abs(dy)) * tan22_5 {
            return PixelPoint(x: start.x, y: end.y)
        }
        let length = min(abs(dx), abs(dy))
        return PixelPoint(x: start.x + (dx < 0 ? -length : length), y: start.y + (dy < 0 ? -length : length))
    }
}
