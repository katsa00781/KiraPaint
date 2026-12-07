//
//  CurveToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct CurveToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeContext(usesColor2: Bool = false) throws -> ToolContext {
        ToolContext(
            bitmap: try #require(Bitmap(width: 40, height: 40)),
            colors: ColorPair(color1: red, color2: blue),
            usesColor2: usesColor2,
            brushSize: 1
        )
    }

    private func drag(_ tool: inout CurveTool, from start: PixelPoint, to end: PixelPoint, context: ToolContext) {
        tool.mouseDown(at: start, context: context)
        tool.mouseDragged(to: end, context: context)
        tool.mouseUp(at: end, context: context)
    }

    @Test func threeDragsDrawTheCurveOnlyAtTheEnd() throws {
        let context = try makeContext()
        var tool = CurveTool()

        drag(&tool, from: PixelPoint(x: 2, y: 30), to: PixelPoint(x: 37, y: 30), context: context)
        #expect(!tool.isComplete)
        #expect(context.bitmap.pixel(x: 20, y: 30) == .white)       // only a preview so far

        drag(&tool, from: PixelPoint(x: 20, y: 2), to: PixelPoint(x: 20, y: 2), context: context)
        #expect(!tool.isComplete)
        #expect(context.bitmap.pixel(x: 20, y: 9) == .white)

        drag(&tool, from: PixelPoint(x: 20, y: 2), to: PixelPoint(x: 20, y: 2), context: context)
        #expect(tool.isComplete)
        #expect(context.bitmap.pixel(x: 2, y: 30) == red)
        #expect(context.bitmap.pixel(x: 20, y: 9) == red)           // bent towards the bend points
        #expect(context.bitmap.pixel(x: 20, y: 30) == .white)
    }

    @Test func previewShowsTheStraightLineAfterTheFirstDrag() throws {
        let context = try makeContext()
        let overlay = try #require(Bitmap(width: 40, height: 40, fill: .transparent))
        var tool = CurveTool()
        drag(&tool, from: PixelPoint(x: 2, y: 30), to: PixelPoint(x: 37, y: 30), context: context)
        tool.drawPreview(on: overlay, context: context)
        #expect(overlay.pixel(x: 20, y: 30) == red)
    }

    @Test func finishDrawsTheUnfinishedCurveAsItIs() throws {
        let context = try makeContext(usesColor2: true)
        var tool = CurveTool()
        drag(&tool, from: PixelPoint(x: 2, y: 20), to: PixelPoint(x: 37, y: 20), context: context)
        tool.finish(context: context)
        #expect(tool.isComplete)
        #expect(context.bitmap.pixel(x: 20, y: 20) == blue)         // straight line in color 2
    }

    @Test func clickWithoutDraggingStartsNothing() throws {
        let context = try makeContext()
        context.bitmap.beginChange()
        var tool = CurveTool()
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        #expect(tool.isComplete)
        #expect(context.bitmap.endChange() == nil)
    }

    @Test func onlyTheLastStrokeChangesThePicture() throws {
        let context = try makeContext()
        var tool = CurveTool()
        var steps: [UndoStep] = []
        for (start, end) in [
            (PixelPoint(x: 2, y: 30), PixelPoint(x: 37, y: 30)),
            (PixelPoint(x: 10, y: 5), PixelPoint(x: 10, y: 5)),
            (PixelPoint(x: 30, y: 5), PixelPoint(x: 30, y: 5)),
        ] {
            context.bitmap.beginChange()
            drag(&tool, from: start, to: end, context: context)
            if let step = context.bitmap.endChange() { steps.append(step) }
        }
        #expect(steps.count == 1)                                   // the curve is one undo step
    }

    @Test func finishingACompleteCurveDoesNothingMore() throws {
        let context = try makeContext()
        var tool = CurveTool()
        drag(&tool, from: PixelPoint(x: 5, y: 5), to: PixelPoint(x: 5, y: 5), context: context)
        context.bitmap.beginChange()
        tool.finish(context: context)
        #expect(context.bitmap.endChange() == nil)
    }
}
