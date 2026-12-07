//
//  ColorPickerToolTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ColorPickerToolTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// Collects what the tool reports through `setColor`.
    private final class Recorder {
        var picked: [PixelColor] = []
    }

    private func makeContext(recorder: Recorder, usesColor2: Bool = false) throws -> ToolContext {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.setPixel(x: 4, y: 4, color: red)
        bitmap.setPixel(x: 8, y: 8, color: blue)
        return ToolContext(
            bitmap: bitmap,
            colors: .standard,
            usesColor2: usesColor2,
            brushSize: 1,
            setColor: { recorder.picked.append($0) }
        )
    }

    @Test func clickReportsTheColorUnderTheCursor() throws {
        let recorder = Recorder()
        let context = try makeContext(recorder: recorder)
        var tool = ColorPickerTool()
        tool.mouseDown(at: PixelPoint(x: 4, y: 4), context: context)
        tool.mouseUp(at: PixelPoint(x: 4, y: 4), context: context)
        #expect(recorder.picked == [red])
    }

    @Test func pickingTheCanvasBackgroundGivesWhite() throws {
        let recorder = Recorder()
        let context = try makeContext(recorder: recorder)
        var tool = ColorPickerTool()
        tool.mouseDown(at: PixelPoint(x: 0, y: 0), context: context)
        #expect(recorder.picked == [.white])
    }

    @Test func clickOutsideTheCanvasPicksNothing() throws {
        let recorder = Recorder()
        let context = try makeContext(recorder: recorder)
        var tool = ColorPickerTool()
        tool.mouseDown(at: PixelPoint(x: -1, y: 5), context: context)
        tool.mouseDown(at: PixelPoint(x: 5, y: 20), context: context)
        #expect(recorder.picked.isEmpty)
    }

    @Test func draggingDoesNotPickAgain() throws {
        let recorder = Recorder()
        let context = try makeContext(recorder: recorder)
        var tool = ColorPickerTool()
        tool.mouseDown(at: PixelPoint(x: 4, y: 4), context: context)
        tool.mouseDragged(to: PixelPoint(x: 8, y: 8), context: context)
        tool.mouseUp(at: PixelPoint(x: 8, y: 8), context: context)
        #expect(recorder.picked == [red])
    }

    @Test func pickingDoesNotChangeThePictureOrRecordUndo() throws {
        let recorder = Recorder()
        let context = try makeContext(recorder: recorder, usesColor2: true)
        context.bitmap.beginChange()
        var tool = ColorPickerTool()
        tool.mouseDown(at: PixelPoint(x: 8, y: 8), context: context)
        tool.mouseUp(at: PixelPoint(x: 8, y: 8), context: context)
        #expect(context.bitmap.endChange() == nil)
        #expect(context.bitmap.pixel(x: 8, y: 8) == blue)
    }
}
