//
//  SelectionToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct SelectionToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// A 20 × 20 white canvas with a red 4 × 4 square at (2, 2); color 2 is blue.
    private func makeContext() throws -> ToolContext {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.fill(rect: PixelRect(x: 2, y: 2, width: 4, height: 4), color: red)
        return ToolContext(
            bitmap: bitmap,
            colors: ColorPair(color1: .black, color2: blue),
            usesColor2: false,
            brushSize: 1
        )
    }

    private func drag(_ tool: inout SelectionTool, from start: PixelPoint, to end: PixelPoint, context: ToolContext) {
        tool.mouseDown(at: start, context: context)
        tool.mouseDragged(to: end, context: context)
        tool.mouseUp(at: end, context: context)
    }

    @Test func dragSelectsTheAreaInsideTheCanvas() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 15, y: 15), to: PixelPoint(x: 30, y: 2), context: context)
        #expect(tool.area == PixelRect(x: 15, y: 2, width: 5, height: 14))
        #expect(!tool.isComplete)
        #expect(!tool.hasMoved)
    }

    @Test func clickWithoutDragSelectsNothing() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        #expect(tool.isComplete)
        #expect(tool.area == nil)
    }

    @Test func pressInsideMovesAndOutsidePlaces() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 5, y: 5), context: context)
        #expect(!tool.finishesOnPress(at: PixelPoint(x: 3, y: 3)))
        #expect(tool.finishesOnPress(at: PixelPoint(x: 6, y: 3)))
        drag(&tool, from: PixelPoint(x: 3, y: 3), to: PixelPoint(x: 13, y: 8), context: context)
        #expect(tool.hasMoved)
        #expect(tool.currentRect == PixelRect(x: 12, y: 7, width: 4, height: 4))
        // Nothing changes in the picture before placing.
        #expect(context.bitmap.pixel(x: 2, y: 2) == red)
        #expect(context.bitmap.pixel(x: 12, y: 7) == .white)
        tool.finish(context: context)
        #expect(tool.isComplete)
        #expect(context.bitmap.pixel(x: 2, y: 2) == blue)        // the hole is color 2
        #expect(context.bitmap.pixel(x: 5, y: 5) == blue)
        #expect(context.bitmap.pixel(x: 12, y: 7) == red)
        #expect(context.bitmap.pixel(x: 15, y: 10) == red)
        #expect(context.bitmap.pixel(x: 16, y: 10) == .white)
    }

    @Test func previewShowsTheMoveOnTheOverlay() throws {
        let context = try makeContext()
        let overlay = try #require(Bitmap(width: 20, height: 20, fill: .transparent))
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 5, y: 5), context: context)
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 4, y: 2), context: context)
        tool.drawPreview(on: overlay, context: context)
        #expect(overlay.pixel(x: 2, y: 2) == blue)
        #expect(overlay.pixel(x: 4, y: 2) == red)
        #expect(overlay.pixel(x: 7, y: 5) == red)
        #expect(overlay.pixel(x: 8, y: 5) == .transparent)
    }

    @Test func unmovedSelectionChangesNothingWhenPlaced() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 0, y: 0), to: PixelPoint(x: 9, y: 9), context: context)
        context.bitmap.beginChange()
        tool.finish(context: context)
        #expect(context.bitmap.endChange() == nil)
    }

    @Test func movedBackToTheStartChangesNothing() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 5, y: 5), context: context)
        drag(&tool, from: PixelPoint(x: 3, y: 3), to: PixelPoint(x: 3, y: 3), context: context)
        context.bitmap.beginChange()
        tool.finish(context: context)
        #expect(context.bitmap.endChange() == nil)
    }

    @Test func movePastTheEdgeCutsOffTheContent() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 5, y: 5), context: context)
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 18, y: 18), context: context)
        tool.finish(context: context)
        #expect(context.bitmap.pixel(x: 18, y: 18) == red)
        #expect(context.bitmap.pixel(x: 19, y: 19) == red)
        #expect(context.bitmap.pixel(x: 2, y: 2) == blue)
    }

    @Test func deleteFillsTheOriginalAreaWithColor2() throws {
        let context = try makeContext()
        var tool = SelectionTool()
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 5, y: 5), context: context)
        drag(&tool, from: PixelPoint(x: 2, y: 2), to: PixelPoint(x: 12, y: 2), context: context)
        tool.deleteContents(context: context)
        #expect(tool.isComplete)
        #expect(context.bitmap.pixel(x: 2, y: 2) == blue)
        #expect(context.bitmap.pixel(x: 12, y: 2) == .white)   // the moved content is gone
    }

    @Test func selectAllStartsWithTheWholeCanvas() throws {
        let context = try makeContext()
        let tool = SelectionTool(selecting: context.bitmap.bounds)
        #expect(tool.currentRect == context.bitmap.bounds)
        #expect(tool.dashedFrame(canvasWidth: 20) == context.bitmap.bounds)
        #expect(!tool.finishesOnPress(at: PixelPoint(x: 19, y: 19)))
    }
}
