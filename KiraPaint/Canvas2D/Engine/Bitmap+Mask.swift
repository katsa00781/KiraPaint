//
//  Bitmap+Mask.swift
//  KiraPaint
//
//  Masked drawing for Paint's free-form selection. No AppKit/SwiftUI imports.
//

nonisolated extension Bitmap {
    /// The mask of the closed outline through `points` (canvas positions),
    /// cut to `rect`: the pixels on the outline and the pixels whose center
    /// is inside it (even-odd rule). Returns `nil` if `rect` is empty or too
    /// large, or if no pixel of `rect` belongs to the outline.
    static func freeFormMask(_ points: [PixelPoint], in rect: PixelRect) -> PixelMask? {
        guard !points.isEmpty, let scratch = Bitmap(width: rect.width, height: rect.height, fill: .transparent)
        else { return nil }
        let shifted = points.map { PixelPoint(x: $0.x - rect.x, y: $0.y - rect.y) }
        if shifted.count >= 3 {
            scratch.drawPolygon(shifted, outline: .black, fill: .black)
        } else {
            scratch.drawLine(from: shifted[0], to: shifted[shifted.count - 1], color: .black)
        }
        var bits: [Bool] = []
        bits.reserveCapacity(rect.width * rect.height)
        for y in 0..<rect.height {
            for x in 0..<rect.width {
                bits.append(scratch.pixel(x: x, y: y)?.a != 0)
            }
        }
        guard bits.contains(true) else { return nil }
        return PixelMask(width: rect.width, height: rect.height, bits: bits)
    }

    /// Fills the pixels of `mask` placed with its top-left corner at
    /// `origin` with `color`. Parts outside the bitmap are cut off.
    func fill(_ mask: PixelMask, at origin: PixelPoint, color: PixelColor) {
        for row in 0..<mask.height {
            for run in mask.runs(inRow: row) {
                fill(rect: PixelRect(x: origin.x + run.x, y: origin.y + row, width: run.width, height: 1), color: color)
            }
        }
    }

    /// Writes only the pixels of `block` that belong to `mask` (same size),
    /// with the top-left corner at `origin`; the others stay unchanged.
    /// Parts outside the bitmap are cut off.
    func draw(_ block: PixelBlock, at origin: PixelPoint, mask: PixelMask) {
        guard mask.width == block.width, mask.height == block.height else { return }
        for row in 0..<mask.height {
            for run in mask.runs(inRow: row) {
                let start = (row * block.width + run.x) * 4
                guard let piece = PixelBlock(
                    width: run.width, height: 1, pixels: Array(block.pixels[start..<start + run.width * 4])
                ) else { continue }
                draw(piece, at: PixelPoint(x: origin.x + run.x, y: origin.y + row))
            }
        }
    }
}

nonisolated extension PixelBlock {
    /// A copy where the pixels outside `mask` (same size) are `color`, e.g.
    /// white for a free-form selection on the clipboard.
    func keeping(_ mask: PixelMask, outside color: PixelColor) -> PixelBlock {
        guard mask.width == width, mask.height == height else { return self }
        var result = pixels
        for index in 0..<width * height where !mask.bits[index] {
            result[index * 4] = color.r
            result[index * 4 + 1] = color.g
            result[index * 4 + 2] = color.b
            result[index * 4 + 3] = color.a
        }
        return PixelBlock(width: width, height: height, pixels: result) ?? self
    }
}
