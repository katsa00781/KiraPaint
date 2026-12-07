//
//  BrushToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct BrushToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeContext(usesColor2: Bool = false, size: Int = 5) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: 30, height: 30)),
            colors: ColorPair(color1: red, color2: blue),
            usesColor2: usesColor2,
            brushSize: size
        )
    }

    @Test func clickPaintsARoundDabInColor1() throws {
        let context = try makeContext()
        var tool = BrushTool()
        tool.mouseDown(at: PixelPoint(x: 15, y: 15), context: context)
        tool.mouseUp(at: PixelPoint(x: 15, y: 15), context: context)
        #expect(context.bitmap.pixel(x: 15, y: 15) == red)
        #expect(context.bitmap.pixel(x: 13, y: 15) == red)
        #expect(context.bitmap.pixel(x: 13, y: 13) == .white)   // the corner of the 5×5 square stays empty
    }

    @Test func rightClickPaintsInColor2() throws {
        let context = try makeContext(usesColor2: true)
        var tool = BrushTool()
        tool.mouseDown(at: PixelPoint(x: 10, y: 10), context: context)
        #expect(context.bitmap.pixel(x: 10, y: 10) == blue)
    }

    @Test func dragConnectsAllMousePointsWithoutGaps() throws {
        let context = try makeContext(size: 3)
        var tool = BrushTool()
        tool.mouseDown(at: PixelPoint(x: 5, y: 5), context: context)
        tool.mouseDragged(to: PixelPoint(x: 20, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 20, y: 12), context: context)
        for x in 5...20 {
            #expect(context.bitmap.pixel(x: x, y: 5) == red)
        }
        #expect(context.bitmap.pixel(x: 20, y: 12) == red)
    }

    @Test func strokeIsOneUndoStep() throws {
        let context = try makeContext()
        context.bitmap.beginChange()
        var tool = BrushTool()
        tool.mouseDown(at: PixelPoint(x: 5, y: 5), context: context)
        tool.mouseDragged(to: PixelPoint(x: 20, y: 5), context: context)
        tool.mouseUp(at: PixelPoint(x: 20, y: 5), context: context)
        let step = try #require(context.bitmap.endChange())

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: context.bitmap)
        #expect(context.bitmap.pixel(x: 12, y: 5) == .white)
    }
}
