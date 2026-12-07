//
//  UndoStackTests.swift
//  KiraPaintTests
//
//  Tests for Bitmap change recording and the undo stack.
//

import Testing
@testable import KiraPaint

struct UndoStackTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeBitmap() throws -> Bitmap {
        try #require(Bitmap(width: 20, height: 20))
    }

    /// Draws `color` into `rect` as one recorded operation and returns its step.
    private func draw(_ color: PixelColor, in rect: PixelRect, on bitmap: Bitmap) throws -> UndoStep {
        bitmap.beginChange()
        bitmap.fill(rect: rect, color: color)
        return try #require(bitmap.endChange())
    }

    @Test func newBitmapIsWhite() throws {
        let bitmap = try makeBitmap()
        #expect(bitmap.pixel(x: 0, y: 0) == .white)
        #expect(bitmap.pixel(x: 19, y: 19) == .white)
        #expect(bitmap.pixel(x: 20, y: 0) == nil)
    }

    @Test func rejectsInvalidSizes() {
        #expect(Bitmap(width: 0, height: 10) == nil)
        #expect(Bitmap(width: 10, height: Bitmap.maxDimension + 1) == nil)
    }

    @Test func stepCoversOnlyChangedRect() throws {
        let bitmap = try makeBitmap()
        let step = try draw(red, in: PixelRect(x: 2, y: 3, width: 4, height: 5), on: bitmap)
        #expect(step.rect == PixelRect(x: 2, y: 3, width: 4, height: 5))
        #expect(step.before.count == 4 * 5 * 4)
    }

    @Test func recordingGrowsToUnionAndKeepsOriginalBefore() throws {
        let bitmap = try makeBitmap()
        bitmap.beginChange()
        bitmap.fill(rect: PixelRect(x: 2, y: 2, width: 3, height: 3), color: red)
        // Overlaps the first area, so its "before" must stay white, not red.
        bitmap.fill(rect: PixelRect(x: 4, y: 4, width: 4, height: 4), color: blue)
        let step = try #require(bitmap.endChange())

        #expect(step.rect == PixelRect(x: 2, y: 2, width: 6, height: 6))
        #expect(step.before.allSatisfy { $0 == 255 })

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: bitmap)
        #expect(bitmap.pixel(x: 4, y: 4) == .white)
        #expect(bitmap.pixel(x: 7, y: 7) == .white)
    }

    @Test func undoAndRedoRestorePixels() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try draw(red, in: PixelRect(x: 5, y: 5, width: 2, height: 2), on: bitmap))

        #expect(bitmap.pixel(x: 5, y: 5) == red)
        let undone = stack.undo(on: bitmap)
        #expect(undone)
        #expect(bitmap.pixel(x: 5, y: 5) == .white)
        let redone = stack.redo(on: bitmap)
        #expect(redone)
        #expect(bitmap.pixel(x: 5, y: 5) == red)
    }

    @Test func undoAndRedoOnEmptyStackDoNothing() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        let undone = stack.undo(on: bitmap)
        let redone = stack.redo(on: bitmap)
        #expect(!undone)
        #expect(!redone)
    }

    @Test func newStepClearsRedoHistory() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        stack.push(try draw(red, in: PixelRect(x: 0, y: 0, width: 2, height: 2), on: bitmap))
        stack.undo(on: bitmap)
        #expect(stack.canRedo)
        stack.push(try draw(blue, in: PixelRect(x: 4, y: 4, width: 2, height: 2), on: bitmap))
        #expect(!stack.canRedo)
    }

    @Test func historyIsLimitedToFiftySteps() throws {
        let bitmap = try makeBitmap()
        var stack = UndoStack()
        for i in 0..<(UndoStack.maxSteps + 10) {
            let color = PixelColor(r: UInt8(i), g: 0, b: 0)
            stack.push(try draw(color, in: PixelRect(x: 0, y: 0, width: 1, height: 1), on: bitmap))
        }
        #expect(stack.undoSteps.count == UndoStack.maxSteps)
    }

    @Test func endChangeWithoutDrawingReturnsNil() throws {
        let bitmap = try makeBitmap()
        bitmap.beginChange()
        #expect(bitmap.endChange() == nil)
    }

    @Test func restoreRejectsWrongSizeOrOutOfBounds() throws {
        let bitmap = try makeBitmap()
        #expect(!bitmap.restore([0, 0, 0, 0], in: PixelRect(x: 0, y: 0, width: 2, height: 2)))
        #expect(!bitmap.restore([0, 0, 0, 0], in: PixelRect(x: 20, y: 0, width: 1, height: 1)))
    }
}
