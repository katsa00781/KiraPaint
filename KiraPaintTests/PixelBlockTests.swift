//
//  PixelBlockTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct PixelBlockTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    @Test func copyBlockReadsTheRectangle() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.setPixel(x: 3, y: 4, color: red)
        bitmap.setPixel(x: 5, y: 6, color: blue)
        let block = try #require(bitmap.copyBlock(PixelRect(x: 3, y: 4, width: 3, height: 3)))
        #expect(block.width == 3 && block.height == 3)
        #expect(block.pixel(x: 0, y: 0) == red)
        #expect(block.pixel(x: 2, y: 2) == blue)
        #expect(block.pixel(x: 1, y: 1) == .white)
        #expect(block.pixel(x: 3, y: 0) == nil)
    }

    @Test func copyBlockRejectsRectanglesOutsideTheBitmap() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        #expect(bitmap.copyBlock(PixelRect(x: 8, y: 0, width: 3, height: 3)) == nil)
        #expect(bitmap.copyBlock(PixelRect(x: 0, y: 0, width: 0, height: 3)) == nil)
    }

    @Test func blockNeedsMatchingByteCount() {
        #expect(PixelBlock(width: 2, height: 2, pixels: [UInt8](repeating: 0, count: 15)) == nil)
        #expect(PixelBlock(width: 0, height: 2, pixels: []) == nil)
        #expect(PixelBlock(width: 2, height: 2, pixels: [UInt8](repeating: 0, count: 16)) != nil)
    }

    @Test func drawWritesTheBlockAndRecordsOnlyItsArea() throws {
        let source = try #require(Bitmap(width: 4, height: 4, fill: red))
        let block = try #require(source.copyBlock(PixelRect(x: 0, y: 0, width: 2, height: 3)))
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.beginChange()
        let area = bitmap.draw(block, at: PixelPoint(x: 4, y: 5))
        let step = try #require(bitmap.endChange())
        #expect(area == PixelRect(x: 4, y: 5, width: 2, height: 3))
        #expect(step.rect == area)
        #expect(bitmap.pixel(x: 4, y: 5) == red)
        #expect(bitmap.pixel(x: 5, y: 7) == red)
        #expect(bitmap.pixel(x: 6, y: 5) == .white)
        #expect(bitmap.pixel(x: 4, y: 8) == .white)
    }

    @Test func drawCutsOffPartsOutsideTheBitmap() throws {
        let bitmap = try #require(Bitmap(width: 5, height: 5))
        bitmap.setPixel(x: 0, y: 0, color: blue)
        bitmap.setPixel(x: 2, y: 2, color: red)
        let block = try #require(bitmap.copyBlock(PixelRect(x: 0, y: 0, width: 3, height: 3)))
        // Moved up-left by 2: only the bottom-right pixel of the block stays.
        #expect(bitmap.draw(block, at: PixelPoint(x: -2, y: -2)) == PixelRect(x: 0, y: 0, width: 1, height: 1))
        #expect(bitmap.pixel(x: 0, y: 0) == red)
        // Moved past the bottom-right corner: the top-left part lands.
        #expect(bitmap.draw(block, at: PixelPoint(x: 4, y: 4)) == PixelRect(x: 4, y: 4, width: 1, height: 1))
        #expect(bitmap.pixel(x: 4, y: 4) == blue)
        #expect(bitmap.draw(block, at: PixelPoint(x: 5, y: 0)) == nil)
    }
}
