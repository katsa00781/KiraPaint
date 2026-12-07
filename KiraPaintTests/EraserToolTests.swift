//
//  EraserToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct EraserToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)
    private let yellow = PixelColor(r: 255, g: 242, b: 0)

    /// A 20×20 bitmap whose row 5 holds red (x 2...4), blue (x 5...7) pixels.
    private func makeContext(usesColor2: Bool, size: Int = 1) throws -> ToolContext {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        for x in 2...4 { bitmap.setPixel(x: x, y: 5, color: red) }
        for x in 5...7 { bitmap.setPixel(x: x, y: 5, color: blue) }
        return ToolContext(
            bitmap: bitmap,
            colors: ColorPair(color1: red, color2: yellow),
            usesColor2: usesColor2,
            brushSize: size
        )
    }

    @Test func leftButtonPaintsColor2OverEverything() throws {
        let context = try makeContext(usesColor2: false)
        var tool = EraserTool()
        tool.mouseDown(at: PixelPoint(x: 2, y: 5), context: context)
        tool.mouseDragged(to: PixelPoint(x: 7, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 7, y: 5), context: context)
        for x in 2...7 {
            #expect(context.bitmap.pixel(x: x, y: 5) == yellow)
        }
        #expect(context.bitmap.pixel(x: 8, y: 5) == .white)
    }

    @Test func rightButtonReplacesOnlyColor1WithColor2() throws {
        let context = try makeContext(usesColor2: true)
        var tool = EraserTool()
        tool.mouseDown(at: PixelPoint(x: 2, y: 5), context: context)
        tool.mouseDragged(to: PixelPoint(x: 7, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 7, y: 5), context: context)
        for x in 2...4 {
            #expect(context.bitmap.pixel(x: x, y: 5) == yellow)  // was color 1
        }
        for x in 5...7 {
            #expect(context.bitmap.pixel(x: x, y: 5) == blue)     // other color stays
        }
        #expect(context.bitmap.pixel(x: 10, y: 5) == .white)
    }

    @Test func eraserUsesTheBrushSizeAsSquare() throws {
        let context = try makeContext(usesColor2: false, size: 3)
        var tool = EraserTool()
        tool.mouseDown(at: PixelPoint(x: 3, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 3, y: 5), context: context)
        #expect(context.bitmap.pixel(x: 2, y: 4) == yellow)
        #expect(context.bitmap.pixel(x: 4, y: 6) == yellow)
        #expect(context.bitmap.pixel(x: 5, y: 5) == blue)   // outside the 3×3 square
    }

    @Test func eraserStrokeIsOneUndoStep() throws {
        let context = try makeContext(usesColor2: false)
        context.bitmap.beginChange()
        var tool = EraserTool()
        tool.mouseDown(at: PixelPoint(x: 2, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 7, y: 5), context: context)
        let step = try #require(context.bitmap.endChange())

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: context.bitmap)
        #expect(context.bitmap.pixel(x: 3, y: 5) == red)
        #expect(context.bitmap.pixel(x: 6, y: 5) == blue)
    }
}
