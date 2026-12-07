//
//  CurveDrawingTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct CurveDrawingTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)

    @Test func controlsOnTheLineGiveAStraightLine() throws {
        let bitmap = try #require(Bitmap(width: 30, height: 10))
        let start = PixelPoint(x: 2, y: 5), end = PixelPoint(x: 27, y: 5)
        bitmap.drawCurve(from: start, control1: start, control2: end, to: end, color: red)
        for x in 2...27 { #expect(bitmap.pixel(x: x, y: 5) == red) }
        for x in 0..<30 {
            #expect(bitmap.pixel(x: x, y: 4) == .white)
            #expect(bitmap.pixel(x: x, y: 6) == .white)
        }
    }

    @Test func curveBendsTowardsTheControlsAndKeepsItsEnds() throws {
        let bitmap = try #require(Bitmap(width: 40, height: 40))
        let start = PixelPoint(x: 2, y: 30), end = PixelPoint(x: 37, y: 30)
        let control = PixelPoint(x: 20, y: 2)
        bitmap.drawCurve(from: start, control1: control, control2: control, to: end, color: red)
        #expect(bitmap.pixel(x: 2, y: 30) == red)
        #expect(bitmap.pixel(x: 37, y: 30) == red)
        #expect(bitmap.pixel(x: 20, y: 30) == .white)          // not a straight line
        // The middle of the curve is at 3/4 of the way to the control point.
        let middle = (0..<40).first { bitmap.pixel(x: 20, y: $0) == red }
        #expect(middle == 9)
    }

    @Test func curvePointsHaveNoGaps() {
        let points = Bitmap.curvePoints(
            from: PixelPoint(x: 0, y: 0), control1: PixelPoint(x: 300, y: 0),
            control2: PixelPoint(x: -100, y: 200), to: PixelPoint(x: 200, y: 200)
        )
        #expect(points.first == PixelPoint(x: 0, y: 0))
        #expect(points.last == PixelPoint(x: 200, y: 200))
        for (a, b) in zip(points, points.dropFirst()) {
            #expect(a != b)
            #expect(max(abs(a.x - b.x), abs(a.y - b.y)) <= 3)
        }
    }

    @Test func singlePointCurveDrawsADab() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        let point = PixelPoint(x: 5, y: 5)
        bitmap.drawCurve(from: point, control1: point, control2: point, to: point, color: red, size: 3)
        #expect(bitmap.pixel(x: 5, y: 5) == red)
        #expect(bitmap.pixel(x: 5, y: 4) == red)
    }

    @Test func thickCurveIsOneUndoStepAndClipped() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        bitmap.beginChange()
        bitmap.drawCurve(
            from: PixelPoint(x: -5, y: 10), control1: PixelPoint(x: 10, y: -20),
            control2: PixelPoint(x: 10, y: 40), to: PixelPoint(x: 25, y: 10),
            color: red, size: 8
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
}
