//
//  BitmapResizeTests.swift
//  KiraPaintTests
//

import CoreGraphics
import Testing
@testable import KiraPaint

struct BitmapResizeTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// A 10×8 bitmap with a red pixel at (2,2), a blue one at (9,7) (the
    /// bottom-right corner) and a blue one at (9,1) (right strip).
    private func makeBitmap() throws -> Bitmap {
        let bitmap = try #require(Bitmap(width: 10, height: 8))
        bitmap.setPixel(x: 2, y: 2, color: red)
        bitmap.setPixel(x: 9, y: 7, color: blue)
        bitmap.setPixel(x: 9, y: 1, color: blue)
        return bitmap
    }

    @Test func enlargingKeepsPixelsAndFillsNewAreaWhite() throws {
        let bitmap = try makeBitmap()
        let step = try #require(bitmap.resize(width: 14, height: 12))
        #expect(bitmap.width == 14)
        #expect(bitmap.height == 12)
        #expect(bitmap.pixel(x: 2, y: 2) == red)
        #expect(bitmap.pixel(x: 9, y: 7) == blue)
        #expect(bitmap.pixel(x: 13, y: 11) == .white)
        #expect(bitmap.pixel(x: 10, y: 0) == .white)
        #expect(step.cutOff.isEmpty)
    }

    @Test func shrinkingCutsOffPixelsAndSavesThem() throws {
        let bitmap = try makeBitmap()
        let step = try #require(bitmap.resize(width: 6, height: 5))
        #expect(bitmap.width == 6)
        #expect(bitmap.height == 5)
        #expect(bitmap.pixel(x: 2, y: 2) == red)
        #expect(bitmap.pixel(x: 9, y: 7) == nil)
        #expect(step.cutOff.count == 2)
        // The strips do not overlap: together they cover old minus new area.
        let saved = step.cutOff.reduce(0) { $0 + $1.rect.width * $1.rect.height }
        #expect(saved == 10 * 8 - 6 * 5)
    }

    @Test func invalidOrUnchangedSizeReturnsNilAndChangesNothing() throws {
        let bitmap = try makeBitmap()
        #expect(bitmap.resize(width: 10, height: 8) == nil)
        #expect(bitmap.resize(width: 0, height: 5) == nil)
        #expect(bitmap.resize(width: 5, height: Bitmap.maxDimension + 1) == nil)
        #expect(bitmap.width == 10)
        #expect(bitmap.height == 8)
        #expect(bitmap.pixel(x: 2, y: 2) == red)
    }

    @Test func canDrawInsideTheNewAreaAfterEnlarging() throws {
        let bitmap = try makeBitmap()
        bitmap.resize(width: 20, height: 20)
        bitmap.drawLine(from: PixelPoint(x: 15, y: 15), to: PixelPoint(x: 19, y: 19), color: red)
        #expect(bitmap.pixel(x: 19, y: 19) == red)
        let image = try #require(bitmap.makeImage())
        #expect(image.width == 20)
        #expect(image.height == 20)
    }

    @Test func undoOfShrinkRestoresSizeAndAllCutOffPixels() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try #require(bitmap.resize(width: 6, height: 5)))

        let undone = stack.undo(on: bitmap)
        #expect(undone)
        #expect(bitmap.width == 10)
        #expect(bitmap.height == 8)
        #expect(bitmap.pixel(x: 2, y: 2) == red)
        #expect(bitmap.pixel(x: 9, y: 1) == blue)   // right strip
        #expect(bitmap.pixel(x: 9, y: 7) == blue)   // corner
        #expect(bitmap.pixel(x: 3, y: 6) == .white) // bottom strip
    }

    @Test func undoAndRedoOfEnlarge() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try #require(bitmap.resize(width: 14, height: 12)))

        let undone = stack.undo(on: bitmap)
        #expect(undone)
        #expect(bitmap.width == 10)
        #expect(bitmap.height == 8)
        #expect(bitmap.pixel(x: 9, y: 7) == blue)

        let redone = stack.redo(on: bitmap)
        #expect(redone)
        #expect(bitmap.width == 14)
        #expect(bitmap.height == 12)
        #expect(bitmap.pixel(x: 13, y: 11) == .white)
    }

    @Test func drawingAndResizingUndoInOrder() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try #require(bitmap.resize(width: 6, height: 5)))

        bitmap.beginChange()
        bitmap.fill(rect: PixelRect(x: 0, y: 0, width: 2, height: 2), color: blue)
        stack.push(try #require(bitmap.endChange()))

        stack.undo(on: bitmap)   // the drawing
        #expect(bitmap.width == 6)
        #expect(bitmap.pixel(x: 0, y: 0) == .white)
        stack.undo(on: bitmap)   // the resize
        #expect(bitmap.width == 10)
        #expect(bitmap.pixel(x: 9, y: 7) == blue)
        stack.redo(on: bitmap)
        stack.redo(on: bitmap)
        #expect(bitmap.width == 6)
        #expect(bitmap.pixel(x: 0, y: 0) == blue)
    }

    @Test func resizeIsOneUndoStepInTheHistoryLimit() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try #require(bitmap.resize(width: 12, height: 9)))
        #expect(stack.undoSteps.count == 1)
        #expect(stack.canUndo)
        #expect(!stack.canRedo)
    }
}
