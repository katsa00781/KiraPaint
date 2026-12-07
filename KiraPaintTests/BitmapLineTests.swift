//
//  BitmapLineTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct BitmapLineTests {

    private func makeBitmap() throws -> Bitmap {
        try #require(Bitmap(width: 20, height: 20))
    }

    @Test func horizontalLineIncludesBothEnds() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: 2, y: 5), to: PixelPoint(x: 8, y: 5), color: .black)
        for x in 2...8 {
            #expect(bitmap.pixel(x: x, y: 5) == .black)
        }
        #expect(bitmap.pixel(x: 1, y: 5) == .white)
        #expect(bitmap.pixel(x: 9, y: 5) == .white)
        #expect(bitmap.pixel(x: 5, y: 4) == .white)
    }

    @Test func diagonalLineHasNoGaps() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: 0, y: 0), to: PixelPoint(x: 9, y: 9), color: .black)
        for i in 0...9 {
            #expect(bitmap.pixel(x: i, y: i) == .black)
        }
    }

    @Test func lineWorksInReverseDirection() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: 8, y: 8), to: PixelPoint(x: 3, y: 2), color: .black)
        #expect(bitmap.pixel(x: 8, y: 8) == .black)
        #expect(bitmap.pixel(x: 3, y: 2) == .black)
    }

    @Test func singlePointDrawsOnePixel() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: 4, y: 4), to: PixelPoint(x: 4, y: 4), color: .black)
        #expect(bitmap.pixel(x: 4, y: 4) == .black)
        #expect(bitmap.pixel(x: 5, y: 4) == .white)
    }

    @Test func brushSizeThreeCoversThreeByThree() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 10, y: 10), color: .black, size: 3)
        for y in 9...11 {
            for x in 9...11 {
                #expect(bitmap.pixel(x: x, y: y) == .black)
            }
        }
        #expect(bitmap.pixel(x: 8, y: 10) == .white)
        #expect(bitmap.pixel(x: 12, y: 10) == .white)
    }

    @Test func partsOutsideTheBitmapAreClipped() throws {
        let bitmap = try makeBitmap()
        bitmap.drawLine(from: PixelPoint(x: -5, y: 3), to: PixelPoint(x: 5, y: 3), color: .black)
        #expect(bitmap.pixel(x: 0, y: 3) == .black)
        #expect(bitmap.pixel(x: 5, y: 3) == .black)
    }

    @Test func replaceChangesOnlyPixelsOfTheTargetColor() throws {
        let bitmap = try makeBitmap()
        let red = PixelColor(r: 255, g: 0, b: 0)
        let blue = PixelColor(r: 0, g: 0, b: 255)
        bitmap.setPixel(x: 2, y: 2, color: red)
        bitmap.setPixel(x: 3, y: 2, color: blue)

        bitmap.replace(in: PixelRect(x: 0, y: 0, width: 10, height: 10), matching: red, with: .white)
        #expect(bitmap.pixel(x: 2, y: 2) == .white)
        #expect(bitmap.pixel(x: 3, y: 2) == blue)
    }

    @Test func replaceStaysInsideItsRectangleAndTheBitmap() throws {
        let bitmap = try makeBitmap()
        let red = PixelColor(r: 255, g: 0, b: 0)
        bitmap.setPixel(x: 1, y: 1, color: red)
        bitmap.setPixel(x: 8, y: 8, color: red)

        bitmap.replace(in: PixelRect(x: 0, y: 0, width: 3, height: 3), matching: red, with: .black)
        #expect(bitmap.pixel(x: 1, y: 1) == .black)
        #expect(bitmap.pixel(x: 8, y: 8) == red)

        // A rectangle partly outside the bitmap must not crash.
        bitmap.replace(in: PixelRect(x: 15, y: 15, width: 5, height: 5), matching: red, with: .black)
        bitmap.replace(in: PixelRect(x: -3, y: -3, width: 5, height: 5), matching: .white, with: .black)
        #expect(bitmap.pixel(x: 0, y: 0) == .black)
    }

    @Test func lineWithReplacingTouchesOnlyMatchingPixels() throws {
        let bitmap = try makeBitmap()
        let red = PixelColor(r: 255, g: 0, b: 0)
        let blue = PixelColor(r: 0, g: 0, b: 255)
        bitmap.setPixel(x: 4, y: 5, color: red)
        bitmap.setPixel(x: 5, y: 5, color: blue)

        bitmap.drawLine(from: PixelPoint(x: 2, y: 5), to: PixelPoint(x: 8, y: 5), color: .white, size: 3, replacing: red)
        #expect(bitmap.pixel(x: 4, y: 5) == .white)   // was red
        #expect(bitmap.pixel(x: 5, y: 5) == blue)     // other color untouched
        #expect(bitmap.pixel(x: 6, y: 5) == .white)
    }

    @Test func oneLineIsOneUndoStepCoveringItsBounds() throws {
        let bitmap = try makeBitmap()
        bitmap.beginChange()
        bitmap.drawLine(from: PixelPoint(x: 2, y: 3), to: PixelPoint(x: 6, y: 9), color: .black)
        let step = try #require(bitmap.endChange())
        #expect(step.rect == PixelRect(x: 2, y: 3, width: 5, height: 7))
        #expect(step.before.allSatisfy { $0 == 255 })
    }
}
