//
//  Bitmap.swift
//  KiraPaint
//
//  The canvas pixel buffer. All pixel changes go through this type
//  (architecture invariant 1). No AppKit/SwiftUI imports.
//

import CoreGraphics

/// The before/after pixels of the rectangle changed by one drawing operation.
/// This is what the undo stack stores (architecture invariant 2).
nonisolated struct UndoStep: Equatable, Sendable {
    let rect: PixelRect
    /// RGBA bytes of `rect` before the operation, row by row, no padding.
    let before: [UInt8]
    /// RGBA bytes of `rect` after the operation, row by row, no padding.
    let after: [UInt8]
}

/// An RGBA8 (premultiplied) pixel buffer backed by a `CGContext`.
///
/// Row 0 is the top of the image. Change recording works like this:
/// call `beginChange()`, perform any number of drawing calls, then call
/// `endChange()` to get one `UndoStep` covering only the rectangle that was
/// touched. Pixels are saved lazily, so no whole-canvas copy is ever made.
nonisolated final class Bitmap {
    /// Largest allowed width and height (code-standards: 4000 × 4000 px).
    static let maxDimension = 4000
    private static let bytesPerPixel = 4

    /// Current size; changes only through `setSize` and `resize`.
    private(set) var width: Int
    private(set) var height: Int

    private var context: CGContext
    private var base: UnsafeMutablePointer<UInt8>
    private var stride: Int

    private var isRecording = false
    private var pendingRect: PixelRect?
    private var pendingBefore: [UInt8] = []

    /// The pixel memory of one bitmap size.
    private struct Storage {
        let context: CGContext
        let base: UnsafeMutablePointer<UInt8>
        let stride: Int
    }

    /// Allocates storage, or returns `nil` if the size is outside
    /// `1...maxDimension` or the system cannot allocate the buffer.
    private static func makeStorage(width: Int, height: Int) -> Storage? {
        guard (1...maxDimension).contains(width),
              (1...maxDimension).contains(height),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: nil,
                  width: width,
                  height: height,
                  bitsPerComponent: 8,
                  bytesPerRow: width * bytesPerPixel,
                  space: colorSpace,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ),
              let data = context.data
        else { return nil }
        return Storage(
            context: context,
            base: data.bindMemory(to: UInt8.self, capacity: context.bytesPerRow * height),
            stride: context.bytesPerRow
        )
    }

    /// Creates a bitmap filled with `color`.
    ///
    /// Returns `nil` if width or height is outside `1...maxDimension`, or if
    /// the system cannot allocate the buffer.
    init?(width: Int, height: Int, fill color: PixelColor = .white) {
        guard let storage = Self.makeStorage(width: width, height: height) else { return nil }
        self.width = width
        self.height = height
        self.context = storage.context
        self.base = storage.base
        self.stride = storage.stride

        fill(rect: bounds, color: color)
    }

    /// The whole bitmap as a rectangle.
    var bounds: PixelRect { PixelRect(x: 0, y: 0, width: width, height: height) }

    // MARK: - Reading

    /// The color at (`x`, `y`), or `nil` if the point is outside the bitmap.
    func pixel(x: Int, y: Int) -> PixelColor? {
        guard x >= 0, y >= 0, x < width, y < height else { return nil }
        let p = base + y * stride + x * Self.bytesPerPixel
        return PixelColor(r: p[0], g: p[1], b: p[2], a: p[3])
    }

    /// A `CGImage` copy of the current content, e.g. for display or export.
    func makeImage() -> CGImage? {
        context.makeImage()
    }

    // MARK: - Writing

    /// Fills `rect` (clipped to the bitmap) with `color`.
    func fill(rect: PixelRect, color: PixelColor) {
        guard let area = rect.intersection(bounds) else { return }
        willModify(area)
        for row in area.y..<area.maxY {
            var p = base + row * stride + area.x * Self.bytesPerPixel
            for _ in 0..<area.width {
                p[0] = color.r
                p[1] = color.g
                p[2] = color.b
                p[3] = color.a
                p += Self.bytesPerPixel
            }
        }
    }

    /// Sets every pixel of `rect` (clipped to the bitmap) that is exactly
    /// `target` to `color`; all other pixels stay unchanged.
    func replace(in rect: PixelRect, matching target: PixelColor, with color: PixelColor) {
        guard let area = rect.intersection(bounds) else { return }
        willModify(area)
        for row in area.y..<area.maxY {
            var p = base + row * stride + area.x * Self.bytesPerPixel
            for _ in 0..<area.width {
                if p[0] == target.r, p[1] == target.g, p[2] == target.b, p[3] == target.a {
                    p[0] = color.r
                    p[1] = color.g
                    p[2] = color.b
                    p[3] = color.a
                }
                p += Self.bytesPerPixel
            }
        }
    }

    /// Paint's fill bucket: sets the area connected to `point` that has
    /// exactly the color of `point` to `color`. Connected means up, down, left
    /// and right (not diagonally). Returns the rectangle that contains the
    /// filled area, or `nil` — and changes nothing — if `point` is outside the
    /// bitmap or already has `color`.
    @discardableResult
    func floodFill(from point: PixelPoint, color: PixelColor) -> PixelRect? {
        guard let target = pixel(x: point.x, y: point.y), target != color else { return nil }

        func matches(_ x: Int, _ y: Int) -> Bool {
            let p = base + y * stride + x * Self.bytesPerPixel
            return p[0] == target.r && p[1] == target.g && p[2] == target.b && p[3] == target.a
        }

        // Scanline fill: find whole horizontal runs, then seed the rows above
        // and below. `visited` keeps every pixel to one run. The area is
        // collected first so the undo area can be saved once, before writing.
        var visited = [Bool](repeating: false, count: width * height)
        var seeds = [point]
        var runs: [(y: Int, left: Int, right: Int)] = []
        var minX = point.x, maxX = point.x, minY = point.y, maxY = point.y

        while let seed = seeds.popLast() {
            let y = seed.y
            guard !visited[y * width + seed.x], matches(seed.x, y) else { continue }

            var left = seed.x
            while left > 0, !visited[y * width + left - 1], matches(left - 1, y) { left -= 1 }
            var right = seed.x
            while right < width - 1, !visited[y * width + right + 1], matches(right + 1, y) { right += 1 }

            for x in left...right { visited[y * width + x] = true }
            runs.append((y, left, right))
            minX = min(minX, left)
            maxX = max(maxX, right)
            minY = min(minY, y)
            maxY = max(maxY, y)

            for neighbor in [y - 1, y + 1] where neighbor >= 0 && neighbor < height {
                var inRun = false
                for x in left...right {
                    let open = !visited[neighbor * width + x] && matches(x, neighbor)
                    if open && !inRun { seeds.append(PixelPoint(x: x, y: neighbor)) }
                    inRun = open
                }
            }
        }

        let area = PixelRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
        willModify(area)
        for run in runs {
            var p = base + run.y * stride + run.left * Self.bytesPerPixel
            for _ in run.left...run.right {
                p[0] = color.r
                p[1] = color.g
                p[2] = color.b
                p[3] = color.a
                p += Self.bytesPerPixel
            }
        }
        return area
    }

    /// Sets one pixel. Points outside the bitmap are ignored.
    func setPixel(x: Int, y: Int, color: PixelColor) {
        fill(rect: PixelRect(x: x, y: y, width: 1, height: 1), color: color)
    }

    /// Draws a straight line from `start` to `end`, both ends included, with
    /// a brush of `size` pixels (a square by default, or a disc with
    /// `shape: .round`) centered on each line point.
    /// A `size` below 1 is treated as 1. Parts outside the bitmap are clipped.
    /// With `replacing`, only pixels that are exactly that color are changed
    /// (Paint's color eraser); otherwise every touched pixel is painted.
    func drawLine(
        from start: PixelPoint,
        to end: PixelPoint,
        color: PixelColor,
        size: Int = 1,
        shape: BrushShape = .square,
        replacing target: PixelColor? = nil
    ) {
        let brush = max(size, 1)
        let offset = brush / 2
        let dabRows = shape.rows(size: brush)

        // Bresenham's line algorithm.
        var x = start.x
        var y = start.y
        let dx = abs(end.x - start.x)
        let dy = -abs(end.y - start.y)
        let stepX = start.x < end.x ? 1 : -1
        let stepY = start.y < end.y ? 1 : -1
        var error = dx + dy

        while true {
            for row in dabRows {
                let run = PixelRect(x: x - offset + row.x, y: y - offset + row.y, width: row.width, height: 1)
                if let target {
                    replace(in: run, matching: target, with: color)
                } else {
                    fill(rect: run, color: color)
                }
            }
            if x == end.x && y == end.y { break }
            let doubled = 2 * error
            if doubled >= dy {
                error += dy
                x += stepX
            }
            if doubled <= dx {
                error += dx
                y += stepY
            }
        }
    }

    // MARK: - Pixel blocks

    /// A copy of the pixels of `rect`, e.g. the content of a selection.
    /// Returns `nil` if `rect` is empty or not completely inside the bitmap.
    func copyBlock(_ rect: PixelRect) -> PixelBlock? {
        guard !rect.isEmpty, bounds.contains(rect) else { return nil }
        return PixelBlock(width: rect.width, height: rect.height, pixels: readPixels(rect))
    }

    /// Writes `block` with its top-left corner at `origin`, replacing the
    /// pixels below it (no blending). Parts outside the bitmap are cut off.
    /// Returns the rectangle that was written, or `nil` if the block lies
    /// completely outside.
    @discardableResult
    func draw(_ block: PixelBlock, at origin: PixelPoint) -> PixelRect? {
        let placed = PixelRect(x: origin.x, y: origin.y, width: block.width, height: block.height)
        guard let area = placed.intersection(bounds) else { return nil }
        willModify(area)
        let rowBytes = area.width * Self.bytesPerPixel
        block.pixels.withUnsafeBufferPointer { source in
            guard let start = source.baseAddress else { return }
            for row in area.y..<area.maxY {
                let sourceOffset = ((row - origin.y) * block.width + (area.x - origin.x)) * Self.bytesPerPixel
                (base + row * stride + area.x * Self.bytesPerPixel).update(from: start + sourceOffset, count: rowBytes)
            }
        }
        return area
    }

    /// Runs Core Graphics drawing (e.g. smoothed text) on the bitmap, limited
    /// to `area` (clipped to the bitmap). Only `area` is recorded for undo,
    /// so it must contain everything `body` draws. Inside `body` the context
    /// has Core Graphics coordinates: the origin is the bottom-left corner
    /// and `y` grows upwards (pixel row `r` is `height - r - 1`).
    func drawWithContext(in area: PixelRect, _ body: (CGContext) -> Void) {
        guard let area = area.intersection(bounds) else { return }
        willModify(area)
        context.saveGState()
        context.clip(to: CGRect(x: area.x, y: height - area.maxY, width: area.width, height: area.height))
        body(context)
        context.restoreGState()
    }

    // MARK: - Canvas size

    /// Changes the bitmap size and returns what undo needs, or `nil` if the
    /// size is unchanged, outside `1...maxDimension`, or cannot be allocated
    /// (the bitmap is then untouched). Pixels inside the overlap of old and
    /// new size are kept; a new area is filled with `color`. Any change
    /// recording in progress is discarded.
    func resize(width newWidth: Int, height newHeight: Int, fill color: PixelColor = .white) -> ResizeStep? {
        guard (newWidth, newHeight) != (width, height),
              (1...Self.maxDimension).contains(newWidth),
              (1...Self.maxDimension).contains(newHeight)
        else { return nil }

        // Remember the old pixels a shrink cuts off: the right strip over the
        // full old height, and the bottom strip left of it (no overlap).
        var cutOff: [SavedArea] = []
        if newWidth < width {
            let strip = PixelRect(x: newWidth, y: 0, width: width - newWidth, height: height)
            cutOff.append(SavedArea(rect: strip, pixels: readPixels(strip)))
        }
        if newHeight < height {
            let strip = PixelRect(x: 0, y: newHeight, width: min(width, newWidth), height: height - newHeight)
            cutOff.append(SavedArea(rect: strip, pixels: readPixels(strip)))
        }
        let step = ResizeStep(
            oldWidth: width, oldHeight: height,
            newWidth: newWidth, newHeight: newHeight,
            fill: color, cutOff: cutOff
        )
        guard setSize(width: newWidth, height: newHeight, fill: color) else { return nil }
        return step
    }

    /// Changes the size without recording anything; used by `resize` and by
    /// undo/redo. Returns `false` and changes nothing if the size is invalid
    /// or cannot be allocated.
    @discardableResult
    func setSize(width newWidth: Int, height newHeight: Int, fill color: PixelColor) -> Bool {
        guard let storage = Self.makeStorage(width: newWidth, height: newHeight) else { return false }

        let oldContext = context   // keeps the old memory alive while copying
        let oldBase = base
        let oldStride = stride
        let keptWidth = min(width, newWidth)
        let keptHeight = min(height, newHeight)

        isRecording = false
        pendingRect = nil
        pendingBefore = []
        width = newWidth
        height = newHeight
        context = storage.context
        base = storage.base
        stride = storage.stride

        fill(rect: bounds, color: color)
        for row in 0..<keptHeight {
            (base + row * stride).update(from: oldBase + row * oldStride, count: keptWidth * Self.bytesPerPixel)
        }
        withExtendedLifetime(oldContext) {}
        return true
    }

    // MARK: - Change recording

    /// Starts recording the area touched by the following drawing calls.
    /// Calling it again discards a recording that was never ended.
    func beginChange() {
        isRecording = true
        pendingRect = nil
        pendingBefore = []
    }

    /// Stops recording and returns the step for everything drawn since
    /// `beginChange()`, or `nil` if nothing was recording or nothing was drawn.
    func endChange() -> UndoStep? {
        defer {
            isRecording = false
            pendingRect = nil
            pendingBefore = []
        }
        guard isRecording, let rect = pendingRect else { return nil }
        return UndoStep(rect: rect, before: pendingBefore, after: readPixels(rect))
    }

    // MARK: - Undo support

    /// Writes `pixels` (RGBA bytes, row by row, no padding) into `rect`.
    ///
    /// Returns `false` and changes nothing if `rect` is not inside the bitmap
    /// or `pixels` does not have exactly `rect.width * rect.height * 4` bytes.
    /// This is not recorded as a change; it is how undo and redo restore pixels.
    @discardableResult
    func restore(_ pixels: [UInt8], in rect: PixelRect) -> Bool {
        guard !rect.isEmpty,
              bounds.contains(rect),
              pixels.count == rect.width * rect.height * Self.bytesPerPixel
        else { return false }

        let rowBytes = rect.width * Self.bytesPerPixel
        pixels.withUnsafeBufferPointer { source in
            guard let start = source.baseAddress else { return }
            for row in 0..<rect.height {
                let destination = base + (rect.y + row) * stride + rect.x * Self.bytesPerPixel
                destination.update(from: start + row * rowBytes, count: rowBytes)
            }
        }
        return true
    }

    // MARK: - Private

    /// Called before every write; saves the "before" pixels of any newly
    /// touched area while a change is being recorded.
    private func willModify(_ area: PixelRect) {
        guard isRecording else { return }

        guard let current = pendingRect else {
            pendingRect = area
            pendingBefore = readPixels(area)
            return
        }
        guard !current.contains(area) else { return }

        // Grow the saved region. Everything outside `current` is still
        // unmodified, so the live pixels are the correct "before" there;
        // inside `current` the already saved pixels win.
        let grown = current.union(area)
        var merged = readPixels(grown)
        let oldRowBytes = current.width * Self.bytesPerPixel
        let newRowBytes = grown.width * Self.bytesPerPixel
        for row in 0..<current.height {
            let sourceStart = row * oldRowBytes
            let destinationStart = (current.y - grown.y + row) * newRowBytes
                + (current.x - grown.x) * Self.bytesPerPixel
            merged.replaceSubrange(
                destinationStart..<destinationStart + oldRowBytes,
                with: pendingBefore[sourceStart..<sourceStart + oldRowBytes]
            )
        }
        pendingRect = grown
        pendingBefore = merged
    }

    /// Copies the pixels of `rect` (must be inside the bitmap) into a packed array.
    private func readPixels(_ rect: PixelRect) -> [UInt8] {
        let rowBytes = rect.width * Self.bytesPerPixel
        var result: [UInt8] = []
        result.reserveCapacity(rowBytes * rect.height)
        for row in 0..<rect.height {
            let start = base + (rect.y + row) * stride + rect.x * Self.bytesPerPixel
            result.append(contentsOf: UnsafeBufferPointer(start: start, count: rowBytes))
        }
        return result
    }
}
