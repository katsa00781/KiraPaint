//
//  PixelTypes.swift
//  KiraPaint
//
//  Small value types shared by the bitmap engine. No AppKit/SwiftUI imports.
//

/// An RGBA color with 8 bits per channel. Components are stored exactly as
/// they are written into the bitmap (premultiplied alpha), so opaque colors
/// (`a == 255`) need no conversion.
nonisolated struct PixelColor: Equatable, Sendable {
    var r: UInt8
    var g: UInt8
    var b: UInt8
    var a: UInt8

    init(r: UInt8, g: UInt8, b: UInt8, a: UInt8 = 255) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    static let white = PixelColor(r: 255, g: 255, b: 255)
    static let black = PixelColor(r: 0, g: 0, b: 0)
    /// Fully transparent; the background of the tool preview overlay.
    static let transparent = PixelColor(r: 0, g: 0, b: 0, a: 0)
}

/// The footprint of a brush dab.
nonisolated enum BrushShape: Equatable, Sendable {
    /// A full `size` × `size` square (pencil, eraser).
    case square
    /// A disc whose diameter is `size` (Paint's Brush).
    case round

    /// The horizontal pixel runs of a dab of `size` pixels, one per row from
    /// top to bottom: the first column and the width of each run. Rows
    /// without pixels are left out, so `rows.count` can be below `size`.
    func rows(size: Int) -> [(y: Int, x: Int, width: Int)] {
        switch self {
        case .square:
            return (0..<size).map { (y: $0, x: 0, width: size) }
        case .round:
            // A pixel belongs to the disc when its center is within
            // (size - 0.5) / 2 of the dab center: size 1 is one pixel, size 3 a
            // plus sign, size 5 and 8 a rounded blob.
            let center = Double(size - 1) / 2
            let radius = (Double(size) - 0.5) / 2
            return (0..<size).compactMap { row in
                let dy = Double(row) - center
                let remaining = radius * radius - dy * dy
                guard remaining >= 0 else { return nil }
                let half = remaining.squareRoot()
                let first = Int((center - half - 1e-9).rounded(.up))
                let last = Int((center + half + 1e-9).rounded(.down))
                return (y: row, x: first, width: last - first + 1)
            }
        }
    }
}

/// An integer pixel position; `y` grows downwards from the top-left corner.
nonisolated struct PixelPoint: Equatable, Sendable {
    var x: Int
    var y: Int
}

/// An integer pixel rectangle. The origin is the top-left corner of the
/// bitmap and `y` grows downwards, matching the memory layout of `Bitmap`.
nonisolated struct PixelRect: Equatable, Sendable {
    var x: Int
    var y: Int
    var width: Int
    var height: Int

    var maxX: Int { x + width }
    var maxY: Int { y + height }
    var isEmpty: Bool { width <= 0 || height <= 0 }

    /// The smallest rectangle containing both rectangles.
    func union(_ other: PixelRect) -> PixelRect {
        let minX = min(x, other.x)
        let minY = min(y, other.y)
        return PixelRect(
            x: minX,
            y: minY,
            width: max(maxX, other.maxX) - minX,
            height: max(maxY, other.maxY) - minY
        )
    }

    /// The overlapping area, or `nil` if the rectangles do not overlap.
    func intersection(_ other: PixelRect) -> PixelRect? {
        let minX = max(x, other.x)
        let minY = max(y, other.y)
        let maxX = min(self.maxX, other.maxX)
        let maxY = min(self.maxY, other.maxY)
        guard maxX > minX, maxY > minY else { return nil }
        return PixelRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// `true` if `other` lies completely inside this rectangle.
    func contains(_ other: PixelRect) -> Bool {
        other.x >= x && other.y >= y && other.maxX <= maxX && other.maxY <= maxY
    }
}

/// A rectangle of pixels taken out of a bitmap, e.g. the content of a
/// selection. RGBA bytes (premultiplied), row by row from the top, no padding.
nonisolated struct PixelBlock: Equatable, Sendable {
    let width: Int
    let height: Int
    let pixels: [UInt8]

    /// Returns `nil` if the size is not positive or `pixels` does not hold
    /// exactly `width * height * 4` bytes.
    init?(width: Int, height: Int, pixels: [UInt8]) {
        guard width > 0, height > 0, pixels.count == width * height * 4 else { return nil }
        self.width = width
        self.height = height
        self.pixels = pixels
    }

    /// The color at (`x`, `y`) of the block, or `nil` outside it.
    func pixel(x: Int, y: Int) -> PixelColor? {
        guard x >= 0, y >= 0, x < width, y < height else { return nil }
        let i = (y * width + x) * 4
        return PixelColor(r: pixels[i], g: pixels[i + 1], b: pixels[i + 2], a: pixels[i + 3])
    }
}

/// Which pixels of a rectangle belong to a free-form selection. Row by row
/// from the top, like `PixelBlock`.
nonisolated struct PixelMask: Equatable, Sendable {
    let width: Int
    let height: Int
    let bits: [Bool]

    /// `true` if (`x`, `y`) of the rectangle belongs to the mask.
    func contains(x: Int, y: Int) -> Bool {
        x >= 0 && y >= 0 && x < width && y < height && bits[y * width + x]
    }

    /// The runs of pixels in `row` that belong to the mask, as first column
    /// and width.
    func runs(inRow row: Int) -> [(x: Int, width: Int)] {
        var result: [(x: Int, width: Int)] = []
        var start: Int?
        for x in 0...width {
            let inside = x < width && bits[row * width + x]
            if inside, start == nil { start = x }
            if !inside, let first = start {
                result.append((first, x - first))
                start = nil
            }
        }
        return result
    }
}
