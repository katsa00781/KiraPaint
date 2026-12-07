//
//  ShapeDrawingTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ShapeDrawingTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// The pixels of `area` as text rows: '#' = red, 'o' = blue, '.' = other.
    private func picture(of bitmap: Bitmap, _ area: PixelRect) -> [String] {
        (area.y..<area.maxY).map { y in
            String((area.x..<area.maxX).map { x in
                switch bitmap.pixel(x: x, y: y) {
                case red: "#"
                case blue: "o"
                default: "."
                }
            })
        }
    }

    // MARK: - Rectangle

    @Test func rectangleOutlineCoversExactlyTheBoxBorder() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawRectangle(in: PixelRect(x: 2, y: 2, width: 5, height: 4), outline: red, fill: nil)
        #expect(picture(of: bitmap, PixelRect(x: 1, y: 1, width: 7, height: 6)) == [
            ".......",
            ".#####.",
            ".#...#.",
            ".#...#.",
            ".#####.",
            ".......",
        ])
    }

    @Test func rectangleWithOutlineAndFillUsesBothColors() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawRectangle(in: PixelRect(x: 0, y: 0, width: 6, height: 5), outline: red, fill: blue)
        #expect(picture(of: bitmap, PixelRect(x: 0, y: 0, width: 6, height: 5)) == [
            "######",
            "#oooo#",
            "#oooo#",
            "#oooo#",
            "######",
        ])
    }

    @Test func thickRectangleOutlineStaysInsideTheBox() throws {
        let bitmap = try #require(Bitmap(width: 12, height: 12))
        bitmap.drawRectangle(in: PixelRect(x: 1, y: 1, width: 8, height: 8), outline: red, fill: blue, thickness: 3)
        let rows = picture(of: bitmap, PixelRect(x: 0, y: 0, width: 10, height: 10))
        #expect(rows[0] == "..........")
        #expect(rows[1] == ".########.")
        #expect(rows[4] == ".###oo###.")
        #expect(rows[8] == ".########.")
        #expect(rows[9] == "..........")
    }

    @Test func outlineThickerThanHalfTheBoxCoversEverything() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawRectangle(in: PixelRect(x: 0, y: 0, width: 4, height: 4), outline: red, fill: blue, thickness: 8)
        #expect(picture(of: bitmap, PixelRect(x: 0, y: 0, width: 4, height: 4)) == ["####", "####", "####", "####"])
    }

    @Test func fillOnlyRectangleCoversTheWholeBox() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawRectangle(in: PixelRect(x: 1, y: 1, width: 3, height: 2), outline: nil, fill: blue)
        #expect(picture(of: bitmap, PixelRect(x: 0, y: 0, width: 5, height: 4)) == [".....", ".ooo.", ".ooo.", "....."])
    }

    // MARK: - Ellipse

    @Test func smallEllipseOutlineIsRound() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawEllipse(in: PixelRect(x: 0, y: 0, width: 5, height: 5), outline: red, fill: nil)
        #expect(picture(of: bitmap, PixelRect(x: 0, y: 0, width: 5, height: 5)) == [
            ".###.",
            "#...#",
            "#...#",
            "#...#",
            ".###.",
        ])
    }

    @Test func ellipseFillSitsInsideTheOutline() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawEllipse(in: PixelRect(x: 0, y: 0, width: 5, height: 5), outline: red, fill: blue)
        #expect(picture(of: bitmap, PixelRect(x: 0, y: 0, width: 5, height: 5)) == [
            ".###.",
            "#ooo#",
            "#ooo#",
            "#ooo#",
            ".###.",
        ])
    }

    @Test func ellipseIsSymmetric() throws {
        let bitmap = try #require(Bitmap(width: 40, height: 40))
        let box = PixelRect(x: 3, y: 4, width: 30, height: 17)
        bitmap.drawEllipse(in: box, outline: red, fill: blue, thickness: 3)
        let rows = picture(of: bitmap, box)
        #expect(rows == rows.reversed())
        #expect(rows.allSatisfy { $0 == String($0.reversed()) })
        #expect(rows.allSatisfy { $0.contains("#") })       // every row is part of the shape
        #expect(rows[0].first == ".")                        // the corners stay empty
    }

    @Test(arguments: [
        PixelRect(x: 2, y: 2, width: 41, height: 23),
        PixelRect(x: 2, y: 2, width: 7, height: 40),
        PixelRect(x: 5, y: 5, width: 4, height: 4),
        PixelRect(x: 1, y: 1, width: 45, height: 45),
    ])
    func onePixelEllipseOutlineIsClosedForTheFillBucket(box: PixelRect) throws {
        let bitmap = try #require(Bitmap(width: 50, height: 50))
        bitmap.drawEllipse(in: box, outline: red, fill: nil)
        let center = PixelPoint(x: box.x + box.width / 2, y: box.y + box.height / 2)
        if bitmap.pixel(x: center.x, y: center.y) == .white {
            bitmap.floodFill(from: center, color: blue)
        }
        #expect(bitmap.pixel(x: box.x, y: box.y) == .white)          // corner of the box
        #expect(bitmap.pixel(x: 0, y: 0) == .white)                  // outside the box
        #expect(bitmap.pixel(x: 49, y: 49) == .white)
    }

    @Test func thinBoxesStillDrawEveryRow() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.drawEllipse(in: PixelRect(x: 2, y: 0, width: 1, height: 6), outline: red, fill: nil)
        bitmap.drawEllipse(in: PixelRect(x: 4, y: 0, width: 6, height: 1), outline: red, fill: nil)
        for y in 0..<6 { #expect(bitmap.pixel(x: 2, y: y) == red) }
        for x in 4..<10 { #expect(bitmap.pixel(x: x, y: 0) == red) }
    }

    // MARK: - Common

    @Test func noOutlineAndNoFillDrawsNothing() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.beginChange()
        bitmap.drawRectangle(in: PixelRect(x: 1, y: 1, width: 5, height: 5), outline: nil, fill: nil)
        bitmap.drawEllipse(in: PixelRect(x: 1, y: 1, width: 5, height: 5), outline: nil, fill: nil)
        #expect(bitmap.endChange() == nil)
    }

    @Test func shapePartlyOutsideTheCanvasIsClippedAndOneUndoStep() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.beginChange()
        bitmap.drawEllipse(in: PixelRect(x: 10, y: -5, width: 20, height: 20), outline: red, fill: blue, thickness: 5)
        let step = try #require(bitmap.endChange())
        #expect(bitmap.bounds.contains(step.rect))
        #expect(bitmap.pixel(x: 19, y: 5) == blue || bitmap.pixel(x: 19, y: 5) == red)

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: bitmap)
        for x in 0..<20 {
            for y in 0..<20 { #expect(bitmap.pixel(x: x, y: y) == .white) }
        }
    }
}
