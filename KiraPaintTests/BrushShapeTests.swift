//
//  BrushShapeTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct BrushShapeTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)

    /// The dab of `size` as text rows, '#' = painted, '.' = not painted.
    private func picture(of shape: BrushShape, size: Int) throws -> [String] {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.drawLine(
            from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 10, y: 10),
            color: .black, size: size, shape: shape
        )
        let top = 10 - size / 2
        return (top..<top + size).map { y in
            String((10 - size / 2..<10 - size / 2 + size).map { x in
                bitmap.pixel(x: x, y: y) == .black ? "#" : "."
            })
        }
    }

    @Test func squareIsAFullSquare() throws {
        #expect(try picture(of: .square, size: 3) == ["###", "###", "###"])
    }

    @Test func roundSizeOneIsOnePixel() throws {
        #expect(try picture(of: .round, size: 1) == ["#"])
    }

    @Test func roundSizeThreeIsAPlusSign() throws {
        #expect(try picture(of: .round, size: 3) == [".#.", "###", ".#."])
    }

    @Test func roundSizeFiveIsARoundedBlob() throws {
        #expect(try picture(of: .round, size: 5) == [".###.", "#####", "#####", "#####", ".###."])
    }

    @Test func roundSizeEightIsSymmetricAndRound() throws {
        let rows = try picture(of: .round, size: 8)
        #expect(rows.count == 8)
        #expect(rows == rows.reversed())                                // top-bottom symmetric
        #expect(rows.allSatisfy { $0 == String($0.reversed()) })       // left-right symmetric
        #expect(rows[0].first == ".")                                   // corners are empty
        #expect(rows[3] == "########")                                  // the middle rows are full
    }

    @Test func roundLineHasNoGapsAndIsThickerThanThePencil() throws {
        let bitmap = try #require(Bitmap(width: 30, height: 30))
        bitmap.drawLine(
            from: PixelPoint(x: 5, y: 15), to: PixelPoint(x: 25, y: 15),
            color: .black, size: 5, shape: .round
        )
        for x in 5...25 {
            for y in 13...17 where !(y == 13 || y == 17) || (x > 5 && x < 25) {
                #expect(bitmap.pixel(x: x, y: y) == .black)
            }
        }
        #expect(bitmap.pixel(x: 15, y: 12) == .white)
        #expect(bitmap.pixel(x: 15, y: 18) == .white)
    }

    @Test func roundShapeWorksWithReplacing() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.setPixel(x: 10, y: 10, color: red)
        bitmap.setPixel(x: 10, y: 8, color: .black)
        bitmap.drawLine(
            from: PixelPoint(x: 10, y: 10), to: PixelPoint(x: 10, y: 10),
            color: .white, size: 5, shape: .round, replacing: red
        )
        #expect(bitmap.pixel(x: 10, y: 10) == .white)   // red replaced
        #expect(bitmap.pixel(x: 10, y: 8) == .black)    // other color kept
    }

    @Test func roundStrokeIsOneUndoStepAtTheEdgeOfTheCanvas() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.beginChange()
        bitmap.drawLine(
            from: PixelPoint(x: 0, y: 0), to: PixelPoint(x: 5, y: 0),
            color: red, size: 8, shape: .round
        )
        let step = try #require(bitmap.endChange())
        #expect(step.rect.x == 0)
        #expect(step.rect.y == 0)

        var stack = UndoStack()
        stack.push(step)
        stack.undo(on: bitmap)
        #expect(bitmap.pixel(x: 2, y: 1) == .white)
    }
}
