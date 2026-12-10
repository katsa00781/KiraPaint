//
//  ShapeToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ShapeToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeContext(usesColor2: Bool = false, shift: Bool = false, size: Int = 1) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: 30, height: 30)),
            colors: ColorPair(color1: red, color2: blue),
            usesColor2: usesColor2,
            brushSize: size,
            constrainsProportions: shift
        )
    }

    private func drag(
        _ tool: inout ShapeTool,
        from start: PixelPoint,
        to end: PixelPoint,
        context: ToolContext
    ) {
        tool.mouseDown(at: start, context: context)
        tool.mouseDragged(to: end, context: context)
        tool.mouseUp(at: end, context: context)
    }

    @Test func leftDragDrawsARectangleOutlineInColor1() throws {
        let context = try makeContext()
        var tool = ShapeTool(kind: .rectangle, outline: .solid, fill: .none)
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 15, y: 10), context: context)
        #expect(context.bitmap.pixel(x: 5, y: 5) == red)
        #expect(context.bitmap.pixel(x: 15, y: 10) == red)
        #expect(context.bitmap.pixel(x: 10, y: 7) == .white)    // no fill
        #expect(context.bitmap.pixel(x: 16, y: 10) == .white)   // nothing outside the box
    }

    @Test func rightDragSwapsOutlineAndFillColors() throws {
        let context = try makeContext(usesColor2: true)
        var tool = ShapeTool(kind: .rectangle, outline: .solid, fill: .solid)
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 15, y: 10), context: context)
        #expect(context.bitmap.pixel(x: 5, y: 5) == blue)       // outline: color 2
        #expect(context.bitmap.pixel(x: 10, y: 7) == red)       // fill: color 1
    }

    @Test func draggingOnlyPreviewsAndMouseUpDraws() throws {
        let context = try makeContext()
        let overlay = try #require(Bitmap(width: 30, height: 30, fill: .transparent))
        var tool = ShapeTool(kind: .ellipse, outline: .solid, fill: .none)
        tool.mouseDown(at: PixelPoint(x: 2, y: 2), context: context)
        tool.mouseDragged(to: PixelPoint(x: 20, y: 20), context: context)
        tool.drawPreview(on: overlay, context: context)

        #expect(context.bitmap.pixel(x: 11, y: 2) == .white)    // the picture is untouched
        #expect(overlay.pixel(x: 11, y: 2) == red)              // the preview shows the outline

        tool.mouseUp(at: PixelPoint(x: 20, y: 20), context: context)
        #expect(context.bitmap.pixel(x: 11, y: 2) == red)
    }

    @Test func clickWithoutDraggingDrawsNothing() throws {
        let context = try makeContext()
        context.bitmap.beginChange()
        var tool = ShapeTool(kind: .rectangle, outline: .solid, fill: .solid)
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        #expect(context.bitmap.endChange() == nil)
    }

    @Test func shiftMakesASquareFromTheShorterSide() {
        let box = ShapeTool.box(from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 2, y: 25), square: true)
        #expect(box == PixelRect(x: 2, y: 10, width: 9, height: 9))
    }

    @Test func boxWithoutShiftCoversBothPoints() {
        let box = ShapeTool.box(from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 2, y: 25), square: false)
        #expect(box == PixelRect(x: 2, y: 10, width: 9, height: 16))
    }

    @Test func shiftSnapsALineToTheClosestDirection() {
        let start = PixelPoint(x: 10, y: 10)
        #expect(ShapeTool.snapped(PixelPoint(x: 20, y: 13), from: start) == PixelPoint(x: 20, y: 10))
        #expect(ShapeTool.snapped(PixelPoint(x: 12, y: 0), from: start) == PixelPoint(x: 10, y: 0))
        #expect(ShapeTool.snapped(PixelPoint(x: 0, y: 19), from: start) == PixelPoint(x: 1, y: 19))
    }

    @Test func lineUsesTheButtonColorAndSize() throws {
        let context = try makeContext(usesColor2: true, size: 3)
        var tool = ShapeTool(kind: .line, outline: .solid, fill: .none)
        drag(&tool, from: PixelPoint(x: 5, y: 15), to: PixelPoint(x: 25, y: 15), context: context)
        #expect(context.bitmap.pixel(x: 15, y: 15) == blue)
        #expect(context.bitmap.pixel(x: 15, y: 14) == blue)     // 3 px thick
        #expect(context.bitmap.pixel(x: 15, y: 17) == .white)
    }

    @Test func triangleHasItsApexAtTheTopMiddle() throws {
        let context = try makeContext()
        var tool = ShapeTool(kind: .triangle, outline: .solid, fill: .solid)
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 22, y: 20), context: context)
        #expect(context.bitmap.pixel(x: 12, y: 2) == red)       // apex
        #expect(context.bitmap.pixel(x: 2, y: 20) == red)       // base corners
        #expect(context.bitmap.pixel(x: 22, y: 20) == red)
        #expect(context.bitmap.pixel(x: 12, y: 15) == blue)     // fill: color 2
        #expect(context.bitmap.pixel(x: 3, y: 3) == .white)     // outside the triangle
    }

    @Test func rightDragArrowSwapsColors() throws {
        let context = try makeContext(usesColor2: true)
        var tool = ShapeTool(kind: .arrow(.right), outline: .solid, fill: .solid)
        drag(&tool, from: PixelPoint(x: 0, y: 0), to: PixelPoint(x: 28, y: 20), context: context)
        #expect(context.bitmap.pixel(x: 28, y: 10) == blue)     // arrow tip: outline color 2
        #expect(context.bitmap.pixel(x: 7, y: 10) == red)       // shaft: fill color 1
        #expect(context.bitmap.pixel(x: 7, y: 2) == .white)     // above the shaft
    }

    @Test(arguments: [ShapeKind.triangle, .arrow(.right), .arrow(.left), .arrow(.up), .arrow(.down), .star])
    func thickPolygonOutlineStaysInsideTheBox(kind: ShapeKind) throws {
        let context = try makeContext(size: 8)
        var tool = ShapeTool(kind: kind, outline: .solid, fill: .none)
        context.bitmap.beginChange()
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 24, y: 24), context: context)
        let step = try #require(context.bitmap.endChange())
        #expect(PixelRect(x: 5, y: 5, width: 20, height: 20).contains(step.rect))
    }

    @Test func shapeIsOneUndoStep() throws {
        let context = try makeContext(size: 5)
        context.bitmap.beginChange()
        var tool = ShapeTool(kind: .ellipse, outline: .solid, fill: .solid)
        drag(&tool, from: PixelPoint(x: 3, y: 3), to: PixelPoint(x: 26, y: 20), context: context)
        let step = try #require(context.bitmap.endChange())

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: context.bitmap)
        #expect(context.bitmap.pixel(x: 14, y: 11) == .white)
        #expect(context.bitmap.pixel(x: 14, y: 3) == .white)
    }
}
