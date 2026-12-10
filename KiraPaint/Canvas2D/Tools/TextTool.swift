//
//  TextTool.swift
//  KiraPaint
//
//  Paint's text box: a click or drag places the box, the canvas lets the
//  user type into it, and `finish` draws the text into the picture.
//

import CoreText

struct TextTool: Tool {
    /// Width of a box placed by a click (provisional).
    static let clickBoxWidth = 200

    var style: TextStyle
    /// The text as shown in the box, one entry per (wrapped) line; set by
    /// the canvas while the user types.
    var lines: [String] = []

    private var start: PixelPoint?
    private var end: PixelPoint?
    /// The box placed by the first stroke; `nil` while it is being dragged.
    private(set) var box: PixelRect?
    private(set) var isComplete = false

    init(style: TextStyle) {
        self.style = style
    }

    var usesPreview: Bool { true }
    /// The press after the box is placed lands outside it (presses inside go
    /// to the text field), and it only ends the box.
    func finishesOnPress(at point: PixelPoint) -> Bool { true }

    mutating func mouseDown(at point: PixelPoint, context: ToolContext) {
        guard box == nil else { return }
        start = point
        end = point
    }

    mutating func mouseDragged(to point: PixelPoint, context: ToolContext) {
        guard box == nil else { return }
        end = point
    }

    mutating func mouseUp(at point: PixelPoint, context: ToolContext) {
        guard box == nil, let start else { return }
        end = point
        box = Self.box(from: start, to: point, canvasWidth: context.bitmap.width, lineHeight: lineHeight)
    }

    mutating func finish(context: ToolContext) {
        guard !isComplete else { return }
        draw(on: context.bitmap, context: context)
        isComplete = true
    }

    func drawPreview(on overlay: Bitmap, context: ToolContext) {
        draw(on: overlay, context: context)
    }

    func dashedFrame(canvasWidth: Int) -> PixelRect? { currentBox(canvasWidth: canvasWidth) }

    /// The box being dragged (before the mouse up) or the placed box.
    func currentBox(canvasWidth: Int) -> PixelRect? {
        if let box { return box }
        guard let start, let end else { return nil }
        return Self.box(from: start, to: end, canvasWidth: canvasWidth, lineHeight: lineHeight)
    }

    var font: CTFont { style.font }
    var lineHeight: Int { Bitmap.textLineHeight(for: font) }

    /// The box between the press and release points, inside the canvas
    /// width and at least one line high. A drag narrower than one line counts
    /// as a click: the box is then `clickBoxWidth` wide (or the canvas width,
    /// if smaller), moved left if needed so it does not reach past the
    /// right edge.
    static func box(from start: PixelPoint, to end: PixelPoint, canvasWidth: Int, lineHeight: Int) -> PixelRect {
        let left = max(0, min(start.x, end.x))
        let right = min(canvasWidth, max(start.x, end.x) + 1)
        let top = min(start.y, end.y)
        let height = max(lineHeight, abs(end.y - start.y) + 1)
        if right - left >= lineHeight {
            return PixelRect(x: left, y: top, width: right - left, height: height)
        }
        let width = min(clickBoxWidth, canvasWidth)
        let x = max(0, min(start.x, canvasWidth - width))
        return PixelRect(x: x, y: start.y, width: width, height: height)
    }

    private func draw(on bitmap: Bitmap, context: ToolContext) {
        guard let box else { return }
        bitmap.drawText(lines, at: PixelPoint(x: box.x, y: box.y), font: font, color: context.color)
    }
}

extension TextStyle {
    /// The regular face of the font family at the pixel size; an unknown
    /// family falls back to the system's default font.
    var font: CTFont {
        let descriptor = CTFontDescriptorCreateWithAttributes(
            [kCTFontFamilyNameAttribute: fontFamily] as CFDictionary
        )
        return CTFontCreateWithFontDescriptor(descriptor, pixelSize, nil)
    }
}
