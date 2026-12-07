//
//  FillToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct FillToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeContext(usesColor2: Bool) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: 20, height: 20)),
            colors: ColorPair(color1: red, color2: blue),
            usesColor2: usesColor2,
            brushSize: 1
        )
    }

    @Test func leftClickFillsWithColor1() throws {
        let context = try makeContext(usesColor2: false)
        var tool = FillTool()
        tool.mouseDown(at: PixelPoint(x: 5, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 5, y: 5), context: context)
        #expect(context.bitmap.pixel(x: 0, y: 0) == red)
        #expect(context.bitmap.pixel(x: 19, y: 19) == red)
    }

    @Test func rightClickFillsWithColor2() throws {
        let context = try makeContext(usesColor2: true)
        var tool = FillTool()
        tool.mouseDown(at: PixelPoint(x: 5, y: 5), context: context)
        #expect(context.bitmap.pixel(x: 10, y: 10) == blue)
    }

    @Test func draggingDoesNotFillAgain() throws {
        let context = try makeContext(usesColor2: false)
        // A wall splits the canvas in two halves.
        context.bitmap.drawLine(from: PixelPoint(x: 10, y: 0), to: PixelPoint(x: 10, y: 19), color: .black)

        var tool = FillTool()
        tool.mouseDown(at: PixelPoint(x: 2, y: 2), context: context)
        tool.mouseDragged(to: PixelPoint(x: 15, y: 15), context: context)
        tool.mouseUp(at: PixelPoint(x: 15, y: 15), context: context)
        #expect(context.bitmap.pixel(x: 2, y: 2) == red)
        #expect(context.bitmap.pixel(x: 15, y: 15) == .white)  // the drag did not fill the other half
    }

    @Test func fillingTheSameColorRecordsNoUndoStep() throws {
        let context = try makeContext(usesColor2: false)
        context.bitmap.floodFill(from: PixelPoint(x: 1, y: 1), color: red)

        context.bitmap.beginChange()
        var tool = FillTool()
        tool.mouseDown(at: PixelPoint(x: 5, y: 5), context: context)   // already red
        tool.mouseUp(at: PixelPoint(x: 5, y: 5), context: context)
        #expect(context.bitmap.endChange() == nil)
    }
}
