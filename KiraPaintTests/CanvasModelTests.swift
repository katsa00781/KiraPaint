//
//  CanvasModelTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct CanvasModelTests {

    @Test func startsWithTheFixedDefaultSize() throws {
        let model = try #require(CanvasModel())
        #expect(model.width == 800)
        #expect(model.height == 600)
        #expect(model.bitmap.width == 800)
        #expect(model.bitmap.height == 600)
    }

    @Test func invalidSizeCannotBeCreated() {
        #expect(CanvasModel(width: 0, height: 10) == nil)
        #expect(CanvasModel(width: 10, height: Bitmap.maxDimension + 1) == nil)
    }

    @Test func resizeUpdatesSizeAndUndoRestoresIt() throws {
        let model = try #require(CanvasModel(width: 100, height: 80))
        model.bitmap.setPixel(x: 90, y: 70, color: .black)

        #expect(model.resize(width: 50, height: 40))
        #expect(model.width == 50)
        #expect(model.height == 40)

        #expect(model.undo())
        #expect(model.width == 100)
        #expect(model.height == 80)
        #expect(model.bitmap.pixel(x: 90, y: 70) == .black)

        #expect(model.redo())
        #expect(model.width == 50)
    }

    @Test func unchangedOrInvalidResizeIsIgnored() throws {
        let model = try #require(CanvasModel(width: 100, height: 80))
        #expect(!model.resize(width: 100, height: 80))
        #expect(!model.resize(width: 0, height: 80))
        #expect(!model.undo())   // nothing was recorded
        #expect(model.width == 100)
    }

    @Test func committedStrokeUndoesBeforeAnEarlierResize() throws {
        let model = try #require(CanvasModel(width: 100, height: 80))
        #expect(model.resize(width: 120, height: 90))

        model.bitmap.beginChange()
        model.bitmap.fill(rect: PixelRect(x: 110, y: 85, width: 5, height: 3), color: .black)
        model.commit(try #require(model.bitmap.endChange()))

        #expect(model.undo())    // the stroke
        #expect(model.width == 120)
        #expect(model.bitmap.pixel(x: 110, y: 85) == .white)
        #expect(model.undo())    // the resize
        #expect(model.width == 100)
    }

    @Test func loadReplacesThePictureAndForgetsTheHistory() throws {
        let model = try #require(CanvasModel(width: 20, height: 20))
        model.bitmap.beginChange()
        model.bitmap.setPixel(x: 1, y: 1, color: .black)
        model.commit(try #require(model.bitmap.endChange()))
        model.selectionRect = PixelRect(x: 0, y: 0, width: 2, height: 2)
        let block = try #require(Bitmap(width: 7, height: 5)?.copyBlock(PixelRect(x: 0, y: 0, width: 7, height: 5)))
        #expect(model.load(block))
        #expect(model.width == 7 && model.height == 5)
        #expect(model.selectionRect == nil)
        #expect(!model.undo())
    }
}
