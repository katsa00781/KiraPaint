//
//  FloodFillTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct FloodFillTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    private func makeBitmap(width: Int = 20, height: Int = 20) throws -> Bitmap {
        try #require(Bitmap(width: width, height: height))
    }

    /// Draws a one-pixel black rectangle outline.
    private func outline(_ bitmap: Bitmap, x: Int, y: Int, width: Int, height: Int) {
        let right = x + width - 1
        let bottom = y + height - 1
        bitmap.drawLine(from: PixelPoint(x: x, y: y), to: PixelPoint(x: right, y: y), color: .black)
        bitmap.drawLine(from: PixelPoint(x: right, y: y), to: PixelPoint(x: right, y: bottom), color: .black)
        bitmap.drawLine(from: PixelPoint(x: right, y: bottom), to: PixelPoint(x: x, y: bottom), color: .black)
        bitmap.drawLine(from: PixelPoint(x: x, y: bottom), to: PixelPoint(x: x, y: y), color: .black)
    }

    @Test func fillsTheWholeEmptyCanvas() throws {
        let bitmap = try makeBitmap()
        let area = bitmap.floodFill(from: PixelPoint(x: 5, y: 5), color: red)
        #expect(area == bitmap.bounds)
        #expect(bitmap.pixel(x: 0, y: 0) == red)
        #expect(bitmap.pixel(x: 19, y: 19) == red)
    }

    @Test func fillsOnlyInsideAClosedOutline() throws {
        let bitmap = try makeBitmap()
        outline(bitmap, x: 4, y: 4, width: 8, height: 8)

        let area = bitmap.floodFill(from: PixelPoint(x: 6, y: 6), color: red)
        #expect(area == PixelRect(x: 5, y: 5, width: 6, height: 6))
        #expect(bitmap.pixel(x: 5, y: 5) == red)
        #expect(bitmap.pixel(x: 10, y: 10) == red)
        #expect(bitmap.pixel(x: 4, y: 4) == .black)   // outline stays
        #expect(bitmap.pixel(x: 2, y: 2) == .white)   // outside stays
    }

    @Test func fillingTheOutsideLeavesTheInsideAlone() throws {
        let bitmap = try makeBitmap()
        outline(bitmap, x: 4, y: 4, width: 8, height: 8)
        bitmap.floodFill(from: PixelPoint(x: 0, y: 0), color: blue)
        #expect(bitmap.pixel(x: 19, y: 19) == blue)
        #expect(bitmap.pixel(x: 7, y: 7) == .white)
    }

    @Test func doesNotLeakThroughADiagonalGap() throws {
        let bitmap = try makeBitmap()
        // A one-pixel diagonal line from corner to corner splits the canvas.
        bitmap.drawLine(from: PixelPoint(x: 0, y: 0), to: PixelPoint(x: 19, y: 19), color: .black)
        bitmap.floodFill(from: PixelPoint(x: 15, y: 2), color: red)
        #expect(bitmap.pixel(x: 15, y: 2) == red)
        #expect(bitmap.pixel(x: 2, y: 15) == .white)
    }

    @Test func fillsAClosedConcaveShapeInBothArms() throws {
        let bitmap = try makeBitmap()
        // A closed L-shaped outline: (2,2) → (10,2) → (10,6) → (6,6) → (6,12) → (2,12) → (2,2).
        let corners = [(2, 2), (10, 2), (10, 6), (6, 6), (6, 12), (2, 12), (2, 2)]
        for (from, to) in zip(corners, corners.dropFirst()) {
            bitmap.drawLine(from: PixelPoint(x: from.0, y: from.1), to: PixelPoint(x: to.0, y: to.1), color: .black)
        }

        bitmap.floodFill(from: PixelPoint(x: 4, y: 4), color: red)
        #expect(bitmap.pixel(x: 9, y: 3) == red)    // horizontal arm
        #expect(bitmap.pixel(x: 4, y: 11) == red)   // vertical arm
        #expect(bitmap.pixel(x: 8, y: 10) == .white) // outside the L, in the notch
        #expect(bitmap.pixel(x: 12, y: 2) == .white) // outside on the right
        #expect(bitmap.pixel(x: 6, y: 8) == .black)  // wall stays
    }

    @Test func anOpenShapeLetsTheFillFlowOutside() throws {
        let bitmap = try makeBitmap()
        // A "U" without a lid: the fill must reach the outside through the top.
        bitmap.drawLine(from: PixelPoint(x: 3, y: 3), to: PixelPoint(x: 3, y: 15), color: .black)
        bitmap.drawLine(from: PixelPoint(x: 3, y: 15), to: PixelPoint(x: 12, y: 15), color: .black)
        bitmap.drawLine(from: PixelPoint(x: 12, y: 15), to: PixelPoint(x: 12, y: 3), color: .black)
        bitmap.floodFill(from: PixelPoint(x: 5, y: 8), color: red)
        #expect(bitmap.pixel(x: 5, y: 14) == red)
        #expect(bitmap.pixel(x: 1, y: 8) == red)    // connected around the open top
        #expect(bitmap.pixel(x: 3, y: 8) == .black)
    }

    @Test func sameColorOrOutsideReturnsNilAndChangesNothing() throws {
        let bitmap = try makeBitmap()
        #expect(bitmap.floodFill(from: PixelPoint(x: 3, y: 3), color: .white) == nil)
        #expect(bitmap.floodFill(from: PixelPoint(x: -1, y: 3), color: red) == nil)
        #expect(bitmap.floodFill(from: PixelPoint(x: 3, y: 20), color: red) == nil)
        #expect(bitmap.pixel(x: 3, y: 3) == .white)
    }

    @Test func fillIsOneUndoStepCoveringTheFilledArea() throws {
        let bitmap = try makeBitmap()
        outline(bitmap, x: 4, y: 4, width: 8, height: 8)

        bitmap.beginChange()
        bitmap.floodFill(from: PixelPoint(x: 6, y: 6), color: red)
        let step = try #require(bitmap.endChange())
        #expect(step.rect == PixelRect(x: 5, y: 5, width: 6, height: 6))

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: bitmap)
        #expect(bitmap.pixel(x: 6, y: 6) == .white)
        #expect(bitmap.pixel(x: 4, y: 4) == .black)
    }

    @Test func largeFillFinishesOnABigCanvas() throws {
        let bitmap = try makeBitmap(width: 1500, height: 1500)
        let area = bitmap.floodFill(from: PixelPoint(x: 700, y: 700), color: red)
        #expect(area == bitmap.bounds)
        #expect(bitmap.pixel(x: 1499, y: 1499) == red)
    }
}
