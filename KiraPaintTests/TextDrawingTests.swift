//
//  TextDrawingTests.swift
//  KiraPaintTests
//

import CoreText
import Testing
@testable import KiraPaint

struct TextDrawingTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let font = CTFontCreateWithName("Arial" as CFString, 32, nil)

    /// The rectangle around every pixel that is not white, or `nil`.
    private func inkBounds(_ bitmap: Bitmap) -> PixelRect? {
        var result: PixelRect?
        for y in 0..<bitmap.height {
            for x in 0..<bitmap.width where bitmap.pixel(x: x, y: y) != .white {
                let pixel = PixelRect(x: x, y: y, width: 1, height: 1)
                result = result.map { $0.union(pixel) } ?? pixel
            }
        }
        return result
    }

    @Test func textIsDrawnInTheColorBelowTheOrigin() throws {
        let bitmap = try #require(Bitmap(width: 120, height: 60))
        bitmap.drawText(["Hi"], at: PixelPoint(x: 10, y: 10), font: font, color: red)
        let ink = try #require(inkBounds(bitmap))
        #expect(ink.x >= 10)
        #expect(ink.y >= 10)
        #expect(ink.maxY <= 10 + Bitmap.textLineHeight(for: font))
        // The middle of the "H" stem is fully red.
        let fullyRed = (ink.y..<ink.maxY).contains { y in
            (ink.x..<ink.maxX).contains { bitmap.pixel(x: $0, y: y) == red }
        }
        #expect(fullyRed)
    }

    @Test func returnedRectangleContainsAllInk() throws {
        let bitmap = try #require(Bitmap(width: 200, height: 120))
        let changed = try #require(
            bitmap.drawText(["Árvíztűrő", "gyp"], at: PixelPoint(x: 5, y: 5), font: font, color: red)
        )
        let ink = try #require(inkBounds(bitmap))
        #expect(changed.contains(ink))
    }

    @Test func secondLineStartsOneLineHeightLower() throws {
        let one = try #require(Bitmap(width: 100, height: 120))
        let two = try #require(Bitmap(width: 100, height: 120))
        one.drawText(["", "I"], at: PixelPoint(x: 10, y: 0), font: font, color: red)
        two.drawText(["I"], at: PixelPoint(x: 10, y: Bitmap.textLineHeight(for: font)), font: font, color: red)
        #expect(inkBounds(one) == inkBounds(two))
    }

    @Test func emptyTextChangesNothing() throws {
        let bitmap = try #require(Bitmap(width: 50, height: 50))
        bitmap.beginChange()
        #expect(bitmap.drawText(["", "   "], at: PixelPoint(x: 0, y: 0), font: font, color: red) == nil)
        #expect(bitmap.endChange() == nil)
        #expect(inkBounds(bitmap) == nil)
    }

    @Test func undoRecordsTheTextArea() throws {
        let bitmap = try #require(Bitmap(width: 100, height: 60))
        bitmap.beginChange()
        let changed = bitmap.drawText(["A"], at: PixelPoint(x: 10, y: 10), font: font, color: red)
        let step = try #require(bitmap.endChange())
        #expect(step.rect == changed)
        #expect(step.before.allSatisfy { $0 == 255 })
    }

    @Test func textOutsideTheBitmapIsClipped() throws {
        let bitmap = try #require(Bitmap(width: 30, height: 30))
        let changed = bitmap.drawText(["Wide text"], at: PixelPoint(x: 10, y: 10), font: font, color: red)
        #expect(changed.map { bitmap.bounds.contains($0) } == true)
        #expect(bitmap.drawText(["A"], at: PixelPoint(x: 100, y: 100), font: font, color: red) == nil)
    }
}
