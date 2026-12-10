//
//  Bitmap+Polygon.swift
//  KiraPaint
//
//  Closed polygons (triangle, arrow, star) and the vertices of those shapes
//  inside a box. No AppKit/SwiftUI imports.
//

import Foundation

nonisolated extension Bitmap {
    /// Draws the closed polygon through `vertices` (pixel positions, at
    /// least 3; fewer draws nothing). The fill covers every pixel whose
    /// center lies inside the polygon; the outline connects the vertices
    /// with round-ended lines of `thickness` pixels (below 1 counts as 1),
    /// centered on the edges. With only a fill, the edges are drawn 1 px in
    /// the fill color so the shape covers its whole outline. `nil` leaves that
    /// part out. A 1 px outline is closed for the 4-connected fill bucket.
    /// Parts outside the bitmap are clipped.
    func drawPolygon(_ vertices: [PixelPoint], outline: PixelColor?, fill: PixelColor?, thickness: Int = 1) {
        guard vertices.count >= 3 else { return }
        if let fill {
            fillPolygon(vertices, color: fill)
            if outline == nil { drawEdges(of: vertices, color: fill, size: 1) }
        }
        if let outline {
            drawEdges(of: vertices, color: outline, size: max(thickness, 1))
        }
    }

    private func drawEdges(of vertices: [PixelPoint], color: PixelColor, size: Int) {
        for index in vertices.indices {
            let next = vertices[(index + 1) % vertices.count]
            drawLine(from: vertices[index], to: next, color: color, size: size, shape: .round)
        }
    }

    /// Scanline fill with the even-odd rule. Vertices count as pixel centers;
    /// the half-open edge test counts a vertex on a scanline only once.
    private func fillPolygon(_ vertices: [PixelPoint], color: PixelColor) {
        guard let minY = vertices.map(\.y).min(), let maxY = vertices.map(\.y).max() else { return }
        let firstRow = max(minY, 0)
        let lastRow = min(maxY, height - 1)
        guard firstRow <= lastRow else { return }

        for y in firstRow...lastRow {
            let scan = Double(y)
            var crossings: [Double] = []
            for index in vertices.indices {
                let a = vertices[index]
                let b = vertices[(index + 1) % vertices.count]
                guard (Double(a.y) <= scan) != (Double(b.y) <= scan) else { continue }
                let t = (scan - Double(a.y)) / Double(b.y - a.y)
                crossings.append(Double(a.x) + t * Double(b.x - a.x))
            }
            crossings.sort()
            for pair in Swift.stride(from: 0, to: crossings.count - 1, by: 2) {
                let first = Int((crossings[pair] - 1e-9).rounded(.up))
                let last = Int((crossings[pair + 1] + 1e-9).rounded(.down))
                guard first <= last else { continue }
                fill(rect: PixelRect(x: first, y: y, width: last - first + 1, height: 1), color: color)
            }
        }
    }
}

/// The way an arrow points.
nonisolated enum ArrowDirection: Equatable, Sendable, CaseIterable {
    case right
    case left
    case up
    case down
}

/// The vertices of Paint's polygon shapes fitted into a box. The box
/// corners are pixel positions: left/top = `box.x`/`box.y`, right/bottom =
/// `box.maxX - 1`/`box.maxY - 1`.
nonisolated enum PolygonShape: Equatable, Sendable {
    /// Apex at the top middle, base along the bottom edge.
    case triangle
    /// Paint's arrows. The right arrow has its head in the right half and its
    /// shaft in the middle half of the height; the others are the same arrow
    /// mirrored or turned to fill the box.
    case arrow(ArrowDirection)
    /// A five-pointed star with one point straight up.
    case star

    func vertices(in box: PixelRect) -> [PixelPoint] {
        guard !box.isEmpty else { return [] }
        let left = box.x, top = box.y
        let right = box.maxX - 1, bottom = box.maxY - 1

        switch self {
        case .triangle:
            return [
                PixelPoint(x: (left + right) / 2, y: top),
                PixelPoint(x: right, y: bottom),
                PixelPoint(x: left, y: bottom),
            ]
        case .arrow(let direction):
            // The right arrow as (along, across) offsets: `along` runs from
            // the tail to the tip, `across` over the arrow's width.
            let horizontal = direction == .right || direction == .left
            let length = horizontal ? right - left : bottom - top
            let breadth = horizontal ? bottom - top : right - left
            let headStart = length / 2
            let middle = breadth / 2
            let shaftNear = breadth / 4
            let shaftFar = breadth - breadth / 4
            let outline = [
                (0, shaftNear), (headStart, shaftNear), (headStart, 0), (length, middle),
                (headStart, breadth), (headStart, shaftFar), (0, shaftFar),
            ]
            return outline.map { along, across in
                switch direction {
                case .right: PixelPoint(x: left + along, y: top + across)
                case .left: PixelPoint(x: right - along, y: top + across)
                case .up: PixelPoint(x: left + across, y: bottom - along)
                case .down: PixelPoint(x: left + across, y: top + along)
                }
            }
        case .star:
            // A regular star (inner radius 0.382 of the outer), then
            // stretched so its outer points touch all four box edges.
            let unit: [(x: Double, y: Double)] = (0..<10).map { index in
                let angle = (-90 + Double(index) * 36) * Double.pi / 180
                let radius = index.isMultiple(of: 2) ? 1 : 0.382
                return (radius * cos(angle), radius * sin(angle))
            }
            let minX = unit.map(\.x).min() ?? -1, maxX = unit.map(\.x).max() ?? 1
            let minY = unit.map(\.y).min() ?? -1, maxY = unit.map(\.y).max() ?? 1
            return unit.map { point in
                PixelPoint(
                    x: left + Int(((point.x - minX) / (maxX - minX) * Double(right - left)).rounded()),
                    y: top + Int(((point.y - minY) / (maxY - minY) * Double(bottom - top)).rounded())
                )
            }
        }
    }
}
