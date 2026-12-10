//
//  TextToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct TextToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeContext(width: Int = 300, usesColor2: Bool = false) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: width, height: 100)),
            colors: ColorPair(color1: red, color2: blue),
            usesColor2: usesColor2,
            brushSize: 1
        )
    }

    private func place(_ tool: inout TextTool, from start: PixelPoint, to end: PixelPoint, context: ToolContext) {
        tool.mouseDown(at: start, context: context)
        tool.mouseDragged(to: end, context: context)
        tool.mouseUp(at: end, context: context)
    }

    private func hasPixel(_ color: PixelColor, in bitmap: Bitmap) -> Bool {
        (0..<bitmap.height).contains { y in (0..<bitmap.width).contains { bitmap.pixel(x: $0, y: y) == color } }
    }

    @Test func clickPlacesADefaultWidthBoxAndStaysOpen() throws {
        let context = try makeContext()
        var tool = TextTool(style: .standard)
        place(&tool, from: PixelPoint(x: 10, y: 20), to: PixelPoint(x: 10, y: 20), context: context)
        #expect(tool.box == PixelRect(x: 10, y: 20, width: TextTool.clickBoxWidth, height: tool.lineHeight))
        #expect(!tool.isComplete)
        #expect(tool.finishesOnPress(at: PixelPoint(x: 0, y: 0)))
    }

    @Test func clickNearTheRightEdgeKeepsTheBoxInside() {
        let box = TextTool.box(from: PixelPoint(x: 250, y: 5), to: PixelPoint(x: 250, y: 5), canvasWidth: 300, lineHeight: 16)
        #expect(box == PixelRect(x: 100, y: 5, width: 200, height: 16))
        let narrow = TextTool.box(from: PixelPoint(x: 50, y: 5), to: PixelPoint(x: 50, y: 5), canvasWidth: 120, lineHeight: 16)
        #expect(narrow == PixelRect(x: 0, y: 5, width: 120, height: 16))
    }

    @Test func dragPlacesTheDraggedBoxInsideTheCanvas() {
        let box = TextTool.box(from: PixelPoint(x: 280, y: 60), to: PixelPoint(x: 200, y: 10), canvasWidth: 250, lineHeight: 16)
        #expect(box == PixelRect(x: 200, y: 10, width: 50, height: 51))
        let flat = TextTool.box(from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 100, y: 12), canvasWidth: 250, lineHeight: 16)
        #expect(flat == PixelRect(x: 10, y: 10, width: 91, height: 16))
    }

    @Test func finishDrawsTheTextInTheButtonColor() throws {
        let context = try makeContext(usesColor2: true)
        var tool = TextTool(style: TextStyle(fontFamily: "Arial", pointSize: 24))
        place(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        tool.lines = ["Kira"]
        #expect(!hasPixel(blue, in: context.bitmap))        // nothing before finishing
        tool.finish(context: context)
        #expect(tool.isComplete)
        #expect(hasPixel(blue, in: context.bitmap))
        #expect(!hasPixel(red, in: context.bitmap))
    }

    @Test func emptyBoxDrawsNothing() throws {
        let context = try makeContext()
        var tool = TextTool(style: .standard)
        place(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        context.bitmap.beginChange()
        tool.finish(context: context)
        #expect(context.bitmap.endChange() == nil)
    }

    @Test func pressesAfterPlacingDoNotMoveTheBox() throws {
        let context = try makeContext()
        var tool = TextTool(style: .standard)
        place(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        let box = tool.box
        place(&tool, from: PixelPoint(x: 50, y: 50), to: PixelPoint(x: 90, y: 90), context: context)
        #expect(tool.box == box)
    }
}
