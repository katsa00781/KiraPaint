//
//  Bitmap+Shapes.swift
//  KiraPaint
//
//  Rectangles and ellipses for the shape tools. Every write goes through
//  `fill(rect:color:)`, so clipping and change recording work as usual.
//  No AppKit/SwiftUI imports.
//

nonisolated extension Bitmap {
    /// Draws a rectangle that exactly covers `box`. The outline of
    /// `thickness` pixels (below 1 counts as 1) lies inside `box`; the fill
    /// covers the inside of the outline, or all of `box` without an outline.
    /// `nil` leaves that part out, so with both `nil` nothing is drawn.
    /// Parts outside the bitmap are clipped; an empty `box` draws nothing.
    func drawRectangle(in box: PixelRect, outline: PixelColor?, fill: PixelColor?, thickness: Int = 1) {
        guard !box.isEmpty else { return }
        let size = max(thickness, 1)

        if let fill {
            let inside = outline == nil ? box : box.inset(by: size)
            if !inside.isEmpty { self.fill(rect: inside, color: fill) }
        }
        guard let outline else { return }
        let bandHeight = min(size, box.height)
        let bandWidth = min(size, box.width)
        self.fill(rect: PixelRect(x: box.x, y: box.y, width: box.width, height: bandHeight), color: outline)
        self.fill(rect: PixelRect(x: box.x, y: box.maxY - bandHeight, width: box.width, height: bandHeight), color: outline)
        self.fill(rect: PixelRect(x: box.x, y: box.y, width: bandWidth, height: box.height), color: outline)
        self.fill(rect: PixelRect(x: box.maxX - bandWidth, y: box.y, width: bandWidth, height: box.height), color: outline)
    }

    /// Draws the ellipse that fits `box`. The outline of `thickness` pixels
    /// (below 1 counts as 1) lies inside `box` and is closed even at 1 px:
    /// neighbouring outline pixels touch at least at a corner, so the
    /// 4-connected fill bucket cannot leak through it. `nil` leaves that part
    /// out. Parts outside the bitmap are clipped; an empty `box` draws nothing.
    func drawEllipse(in box: PixelRect, outline: PixelColor?, fill: PixelColor?, thickness: Int = 1) {
        guard !box.isEmpty else { return }
        let size = max(thickness, 1)
        let outer = Self.ellipseRuns(in: box)
        let innerBox = box.inset(by: size)
        let inner = innerBox.isEmpty ? [] : Self.ellipseRuns(in: innerBox)

        if let fill {
            if outline == nil {
                fillRuns(outer, top: box.y, color: fill)
            } else {
                fillRuns(inner, top: innerBox.y, color: fill)
            }
        }
        guard let outline else { return }

        // The ring is the outer ellipse minus the inner one, row by row. Each
        // side keeps at least one pixel so steep parts stay closed.
        for (row, run) in outer.enumerated() {
            let y = box.y + row
            let innerRow = y - innerBox.y
            guard !inner.isEmpty, (0..<inner.count).contains(innerRow) else {
                fillRun(run, y: y, color: outline)
                continue
            }
            let hole = inner[innerRow]
            let leftEnd = max(run.lowerBound, hole.lowerBound - 1)
            let rightStart = min(run.upperBound, hole.upperBound + 1)
            if leftEnd + 1 >= rightStart {
                fillRun(run, y: y, color: outline)
            } else {
                fillRun(run.lowerBound...leftEnd, y: y, color: outline)
                fillRun(rightStart...run.upperBound, y: y, color: outline)
            }
        }
    }

    /// The pixels of the ellipse that fits `box`: one column range per row
    /// of `box`, from top to bottom. A pixel belongs to the ellipse when its
    /// center lies inside it; a row whose span would be empty keeps its
    /// middle pixel(s), so every row has at least one pixel.
    static func ellipseRuns(in box: PixelRect) -> [ClosedRange<Int>] {
        guard !box.isEmpty else { return [] }
        let radiusX = Double(box.width) / 2
        let radiusY = Double(box.height) / 2
        let centerX = Double(box.x) + radiusX
        let centerY = Double(box.y) + radiusY

        return (0..<box.height).map { row in
            let dy = (Double(box.y + row) + 0.5 - centerY) / radiusY
            let half = radiusX * max(0, 1 - dy * dy).squareRoot()
            // Pixel x is inside when its center x + 0.5 is within `half` of the center.
            var first = Int((centerX - half - 0.5 - 1e-9).rounded(.up))
            var last = Int((centerX + half - 0.5 + 1e-9).rounded(.down))
            if first > last {
                first = Int((centerX - 0.5).rounded(.down))
                last = Int((centerX - 0.5).rounded(.up))
            }
            return max(first, box.x)...min(last, box.maxX - 1)
        }
    }

    private func fillRuns(_ runs: [ClosedRange<Int>], top: Int, color: PixelColor) {
        for (row, run) in runs.enumerated() {
            fillRun(run, y: top + row, color: color)
        }
    }

    private func fillRun(_ run: ClosedRange<Int>, y: Int, color: PixelColor) {
        fill(rect: PixelRect(x: run.lowerBound, y: y, width: run.count, height: 1), color: color)
    }
}

nonisolated extension PixelRect {
    /// The rectangle shrunk by `amount` on every side; can be empty.
    func inset(by amount: Int) -> PixelRect {
        PixelRect(x: x + amount, y: y + amount, width: width - 2 * amount, height: height - 2 * amount)
    }
}
