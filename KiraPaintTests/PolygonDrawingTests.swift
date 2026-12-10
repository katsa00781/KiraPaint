//
//  PolygonDrawingTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct PolygonDrawingTests {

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

    // MARK: - Drawing

    @Test func triangleOutlineAndFill() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        let box = PixelRect(x: 0, y: 0, width: 7, height: 4)
        bitmap.drawPolygon(PolygonShape.triangle.vertices(in: box), outline: red, fill: blue)
        #expect(picture(of: bitmap, box) == [
            "...#...",
            "..#o#..",
            ".#ooo#.",
            "#######",
        ])
    }

    @Test func fillOnlyCoversTheEdgesToo() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        let box = PixelRect(x: 0, y: 0, width: 7, height: 4)
        bitmap.drawPolygon(PolygonShape.triangle.vertices(in: box), outline: nil, fill: blue)
        #expect(picture(of: bitmap, box) == [
            "...o...",
            "..ooo..",
            ".ooooo.",
            "ooooooo",
        ])
    }

    @Test func fewerThanThreeVerticesOrNoColorsDrawNothing() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.beginChange()
        bitmap.drawPolygon([PixelPoint(x: 1, y: 1), PixelPoint(x: 5, y: 5)], outline: red, fill: blue)
        bitmap.drawPolygon(PolygonShape.star.vertices(in: bitmap.bounds), outline: nil, fill: nil)
        #expect(bitmap.endChange() == nil)
    }

    @Test(arguments: [PolygonShape.triangle, .arrow(.right), .arrow(.left), .arrow(.up), .arrow(.down), .star])
    func onePixelOutlineIsClosedForTheFillBucket(shape: PolygonShape) throws {
        let bitmap = try #require(Bitmap(width: 60, height: 60))
        let box = PixelRect(x: 5, y: 5, width: 50, height: 41)
        bitmap.drawPolygon(shape.vertices(in: box), outline: red, fill: nil)
        let center = PixelPoint(x: 30, y: 27)
        #expect(bitmap.pixel(x: center.x, y: center.y) == .white)   // the middle is inside and empty
        bitmap.floodFill(from: center, color: blue)
        #expect(bitmap.pixel(x: 0, y: 0) == .white)                  // nothing leaked out
        #expect(bitmap.pixel(x: 59, y: 59) == .white)
        #expect(bitmap.pixel(x: box.x, y: box.y) == .white)          // box corner is outside every shape
    }

    @Test func thickOutlineIsOneUndoStepAndClipped() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.beginChange()
        bitmap.drawPolygon(
            PolygonShape.star.vertices(in: PixelRect(x: -5, y: -5, width: 30, height: 30)),
            outline: red, fill: blue, thickness: 8
        )
        let step = try #require(bitmap.endChange())
        #expect(bitmap.bounds.contains(step.rect))

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: bitmap)
        for x in 0..<20 {
            for y in 0..<20 { #expect(bitmap.pixel(x: x, y: y) == .white) }
        }
    }

    // MARK: - Geometry

    @Test func shapesTouchAllFourBoxEdges() {
        let box = PixelRect(x: 3, y: 7, width: 41, height: 30)
        for shape in [PolygonShape.triangle, .arrow(.right), .arrow(.left), .arrow(.up), .arrow(.down), .star] {
            let vertices = shape.vertices(in: box)
            #expect(vertices.map(\.x).min() == box.x)
            #expect(vertices.map(\.x).max() == box.maxX - 1)
            #expect(vertices.map(\.y).min() == box.y)
            #expect(vertices.map(\.y).max() == box.maxY - 1)
        }
    }

    @Test func starHasTenVerticesWithTheTopPointInTheMiddle() {
        let vertices = PolygonShape.star.vertices(in: PixelRect(x: 0, y: 0, width: 101, height: 101))
        #expect(vertices.count == 10)
        #expect(vertices[0] == PixelPoint(x: 50, y: 0))
    }

    @Test func arrowHeadIsTheRightHalfAndShaftTheMiddleHalf() {
        let vertices = PolygonShape.arrow(.right).vertices(in: PixelRect(x: 0, y: 0, width: 41, height: 21))
        #expect(vertices == [
            PixelPoint(x: 0, y: 5), PixelPoint(x: 20, y: 5), PixelPoint(x: 20, y: 0),
            PixelPoint(x: 40, y: 10),
            PixelPoint(x: 20, y: 20), PixelPoint(x: 20, y: 15), PixelPoint(x: 0, y: 15),
        ])
    }

    @Test func otherArrowsAreTheRightArrowMirroredOrTurned() {
        let wide = PixelRect(x: 0, y: 0, width: 41, height: 21)
        #expect(PolygonShape.arrow(.left).vertices(in: wide) == [
            PixelPoint(x: 40, y: 5), PixelPoint(x: 20, y: 5), PixelPoint(x: 20, y: 0),
            PixelPoint(x: 0, y: 10),
            PixelPoint(x: 20, y: 20), PixelPoint(x: 20, y: 15), PixelPoint(x: 40, y: 15),
        ])
        // Up: head in the top half, shaft in the middle half of the width.
        let tall = PixelRect(x: 0, y: 0, width: 21, height: 41)
        #expect(PolygonShape.arrow(.up).vertices(in: tall) == [
            PixelPoint(x: 5, y: 40), PixelPoint(x: 5, y: 20), PixelPoint(x: 0, y: 20),
            PixelPoint(x: 10, y: 0),
            PixelPoint(x: 20, y: 20), PixelPoint(x: 15, y: 20), PixelPoint(x: 15, y: 40),
        ])
        #expect(PolygonShape.arrow(.down).vertices(in: tall) == [
            PixelPoint(x: 5, y: 0), PixelPoint(x: 5, y: 20), PixelPoint(x: 0, y: 20),
            PixelPoint(x: 10, y: 40),
            PixelPoint(x: 20, y: 20), PixelPoint(x: 15, y: 20), PixelPoint(x: 15, y: 0),
        ])
    }
}
