//
//  PencilToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct PencilToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)

    private func makeContext(color: PixelColor, size: Int = 1) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: 20, height: 20)),
            colors: ColorPair(color1: color, color2: .white),
            usesColor2: false,
            brushSize: size
        )
    }

    @Test func clickDrawsOnePixel() throws {
        let context = try makeContext(color: red)
        var tool = PencilTool()
        tool.mouseDown(at: PixelPoint(x: 3, y: 3), context: context)
        tool.mouseUp(at: PixelPoint(x: 3, y: 3), context: context)
        #expect(context.bitmap.pixel(x: 3, y: 3) == red)
        #expect(context.bitmap.pixel(x: 4, y: 3) == .white)
    }

    @Test func dragConnectsAllMousePoints() throws {
        let context = try makeContext(color: .black)
        var tool = PencilTool()
        tool.mouseDown(at: PixelPoint(x: 1, y: 1), context: context)
        tool.mouseDragged(to: PixelPoint(x: 10, y: 1), context: context)
        tool.mouseUp(at: PixelPoint(x: 10, y: 6), context: context)
        for x in 1...10 {
            #expect(context.bitmap.pixel(x: x, y: 1) == .black)
        }
        #expect(context.bitmap.pixel(x: 10, y: 6) == .black)
    }

    @Test func strokeIsOneUndoStep() throws {
        let context = try makeContext(color: red)
        context.bitmap.beginChange()
        var tool = PencilTool()
        tool.mouseDown(at: PixelPoint(x: 2, y: 2), context: context)
        tool.mouseDragged(to: PixelPoint(x: 8, y: 2), context: context)
        tool.mouseUp(at: PixelPoint(x: 8, y: 7), context: context)
        let step = try #require(context.bitmap.endChange())

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: context.bitmap)
        #expect(context.bitmap.pixel(x: 5, y: 2) == .white)
        #expect(context.bitmap.pixel(x: 8, y: 7) == .white)
    }
}
