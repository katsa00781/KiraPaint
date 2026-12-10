//
//  PixelMaskTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct PixelMaskTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// The mask as text, one line per row: `#` inside, `.` outside.
    private func picture(_ mask: PixelMask) -> [String] {
        (0..<mask.height).map { y in
            String((0..<mask.width).map { mask.contains(x: $0, y: y) ? "#" : "." })
        }
    }

    @Test func triangleMaskHasItsOutlineAndInside() throws {
        let points = [PixelPoint(x: 10, y: 10), PixelPoint(x: 14, y: 10), PixelPoint(x: 10, y: 14)]
        let mask = try #require(Bitmap.freeFormMask(points, in: PixelRect(x: 10, y: 10, width: 5, height: 5)))
        #expect(picture(mask) == [
            "#####",
            "####.",
            "###..",
            "##...",
            "#....",
        ])
    }

    @Test func shortPathIsALine() throws {
        let points = [PixelPoint(x: 0, y: 0), PixelPoint(x: 3, y: 0)]
        let mask = try #require(Bitmap.freeFormMask(points, in: PixelRect(x: 0, y: 0, width: 4, height: 1)))
        #expect(picture(mask) == ["####"])
    }

    @Test func runsListTheInsidePixels() {
        let mask = PixelMask(width: 6, height: 1, bits: [true, true, false, false, true, false])
        let runs = mask.runs(inRow: 0)
        #expect(runs.map(\.x) == [0, 4])
        #expect(runs.map(\.width) == [2, 1])
    }

    @Test func maskedFillAndDrawTouchOnlyTheMask() throws {
        let mask = PixelMask(width: 2, height: 2, bits: [true, false, false, true])
        let bitmap = try #require(Bitmap(width: 6, height: 6))
        bitmap.fill(mask, at: PixelPoint(x: 1, y: 1), color: blue)
        #expect(bitmap.pixel(x: 1, y: 1) == blue)
        #expect(bitmap.pixel(x: 2, y: 2) == blue)
        #expect(bitmap.pixel(x: 2, y: 1) == .white)

        let block = try #require(Bitmap(width: 2, height: 2, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 2, height: 2)))
        bitmap.draw(block, at: PixelPoint(x: 4, y: 4), mask: mask)
        #expect(bitmap.pixel(x: 4, y: 4) == red)
        #expect(bitmap.pixel(x: 5, y: 5) == red)
        #expect(bitmap.pixel(x: 5, y: 4) == .white)
        // Cut off at the edge without trouble.
        bitmap.draw(block, at: PixelPoint(x: 5, y: -1), mask: mask)
        #expect(bitmap.pixel(x: 5, y: 0) == .white)
    }

    @Test func keepingPaintsTheOutsideWhite() throws {
        let mask = PixelMask(width: 2, height: 1, bits: [true, false])
        let block = try #require(PixelBlock(width: 2, height: 1, pixels: [255, 0, 0, 255, 255, 0, 0, 255]))
        let kept = block.keeping(mask, outside: .white)
        #expect(kept.pixel(x: 0, y: 0) == red)
        #expect(kept.pixel(x: 1, y: 0) == .white)
    }
}
