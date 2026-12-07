//
//  Bitmap+Curve.swift
//  KiraPaint
//
//  Paint's curve: a cubic Bézier drawn as a chain of short lines.
//  No AppKit/SwiftUI imports.
//

nonisolated extension Bitmap {
    /// Draws the cubic Bézier curve from `start` to `end` bent by `control1`
    /// and `control2`, with a round brush of `size` pixels (below 1 counts as
    /// 1). Both ends are included and the curve has no gaps. With both
    /// controls on the straight line it is a straight line. Parts outside
    /// the bitmap are clipped.
    func drawCurve(
        from start: PixelPoint,
        control1: PixelPoint,
        control2: PixelPoint,
        to end: PixelPoint,
        color: PixelColor,
        size: Int = 1
    ) {
        let points = Self.curvePoints(from: start, control1: control1, control2: control2, to: end)
        var previous = start
        for point in points.dropFirst() {
            drawLine(from: previous, to: point, color: color, size: size, shape: .round)
            previous = point
        }
        if points.count == 1 {
            drawLine(from: start, to: start, color: color, size: size, shape: .round)
        }
    }

    /// Points along the curve, starting with `start` and ending with `end`,
    /// close enough (about 2 px apart) that straight lines between them look
    /// smooth. Repeated points are left out.
    static func curvePoints(
        from start: PixelPoint,
        control1: PixelPoint,
        control2: PixelPoint,
        to end: PixelPoint
    ) -> [PixelPoint] {
        // The control polygon is never shorter than the curve, so it bounds
        // the number of segments needed.
        func distance(_ a: PixelPoint, _ b: PixelPoint) -> Double {
            let dx = Double(b.x - a.x), dy = Double(b.y - a.y)
            return (dx * dx + dy * dy).squareRoot()
        }
        let length = distance(start, control1) + distance(control1, control2) + distance(control2, end)
        let segments = max(1, Int((length / 2).rounded(.up)))

        var points = [start]
        for step in 1...segments {
            let t = Double(step) / Double(segments)
            let u = 1 - t
            let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
            let x = a * Double(start.x) + b * Double(control1.x) + c * Double(control2.x) + d * Double(end.x)
            let y = a * Double(start.y) + b * Double(control1.y) + c * Double(control2.y) + d * Double(end.y)
            let point = step == segments ? end : PixelPoint(x: Int(x.rounded()), y: Int(y.rounded()))
            if point != points[points.count - 1] { points.append(point) }
        }
        return points
    }
}
