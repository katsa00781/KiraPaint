//
//  ImageTransform.swift
//  KiraPaint
//
//  Paint's Image operations on a block of pixels: rotate, flip, crop,
//  resize and skew. Used for a selection and for the whole picture.
//  No AppKit/SwiftUI imports.
//

import CoreGraphics
import Foundation

nonisolated enum ImageTransform: Equatable, Sendable {
    case rotateRight
    case rotateLeft
    case rotate180
    case flipHorizontal
    case flipVertical
    /// Keeps only `rect` (must lie inside the block).
    case crop(PixelRect)
    /// Smoothed scaling to the new size (1...maxDimension each).
    case resize(width: Int, height: Int)
    /// Slants by the angles in degrees (−89...89): horizontal moves lower
    /// rows to the right, vertical moves right columns down. The block
    /// grows to hold the result; new corners get `background`.
    case skew(horizontal: Double, vertical: Double, background: PixelColor)
    /// Replaces everything with `block`, e.g. cropping to a moved or
    /// free-form selection.
    case replace(PixelBlock)

    /// The transform that undoes this one without saved pixels, or `nil`
    /// when the old pixels must be saved (crop, resize, skew).
    var inverse: ImageTransform? {
        switch self {
        case .rotateRight: .rotateLeft
        case .rotateLeft: .rotateRight
        case .rotate180, .flipHorizontal, .flipVertical: self
        case .crop, .resize, .skew, .replace: nil
        }
    }
}

nonisolated extension PixelBlock {
    /// The block after `transform`, or `nil` if the result would be empty,
    /// larger than `Bitmap.maxDimension`, or a crop rectangle is not inside.
    func transformed(_ transform: ImageTransform) -> PixelBlock? {
        switch transform {
        case .rotateRight, .rotateLeft, .rotate180, .flipHorizontal, .flipVertical, .crop:
            guard let map = IndexMap(transform, width: width, height: height) else { return nil }
            var result = [UInt8](repeating: 0, count: map.width * map.height * 4)
            for y in 0..<map.height {
                for x in 0..<map.width {
                    let source = map.source(x, y)
                    let from = (source.y * width + source.x) * 4
                    let to = (y * map.width + x) * 4
                    result[to..<to + 4] = pixels[from..<from + 4]
                }
            }
            return PixelBlock(width: map.width, height: map.height, pixels: result)
        case .replace(let block):
            return block
        case .resize(let newWidth, let newHeight):
            guard (1...Bitmap.maxDimension).contains(newWidth),
                  (1...Bitmap.maxDimension).contains(newHeight),
                  let image = Bitmap.make(from: self)?.makeImage(),
                  let output = Bitmap(width: newWidth, height: newHeight, fill: .transparent)
            else { return nil }
            output.drawWithContext(in: output.bounds) { context in
                context.interpolationQuality = .high
                context.draw(image, in: CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
            }
            return output.copyBlock(output.bounds)
        case .skew(let horizontal, let vertical, let background):
            guard abs(horizontal) < 90, abs(vertical) < 90 else { return nil }
            // In top-left pixel coordinates: x' = x + tanH·y, y' = y + tanV·x.
            let tanH = tan(horizontal * .pi / 180), tanV = tan(vertical * .pi / 180)
            let w = Double(width), h = Double(height)
            let corners = [(0.0, 0.0), (w, 0), (0, h), (w, h)].map { x, y in (x + tanH * y, y + tanV * x) }
            let minX = corners.map(\.0).min() ?? 0, maxX = corners.map(\.0).max() ?? w
            let minY = corners.map(\.1).min() ?? 0, maxY = corners.map(\.1).max() ?? h
            let newWidth = Int((maxX - minX - 1e-9).rounded(.up))
            let newHeight = Int((maxY - minY - 1e-9).rounded(.up))
            guard (1...Bitmap.maxDimension).contains(newWidth),
                  (1...Bitmap.maxDimension).contains(newHeight),
                  let image = Bitmap.make(from: self)?.makeImage(),
                  let output = Bitmap(width: newWidth, height: newHeight, fill: background)
            else { return nil }
            output.drawWithContext(in: output.bounds) { context in
                context.interpolationQuality = .high
                // Work in top-left pixel coordinates.
                context.translateBy(x: 0, y: CGFloat(newHeight))
                context.scaleBy(x: 1, y: -1)
                context.concatenate(CGAffineTransform(a: 1, b: tanV, c: tanH, d: 1, tx: -minX, ty: -minY))
                // CGContext.draw puts an image upright for a bottom-left
                // origin, so flip it back inside its own rectangle.
                context.translateBy(x: 0, y: h)
                context.scaleBy(x: 1, y: -1)
                context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            }
            return output.copyBlock(output.bounds)
        }
    }
}

nonisolated extension Bitmap {
    /// Transforms the whole picture; the canvas takes the size of the
    /// result. Returns what undo needs, or `nil` — and changes nothing — if
    /// the transform is not possible (see `PixelBlock.transformed`). Any
    /// change recording in progress is discarded.
    func apply(_ transform: ImageTransform) -> TransformStep? {
        guard let before = copyBlock(bounds),
              let after = before.transformed(transform),
              replaceAll(with: after)
        else { return nil }
        return TransformStep(transform: transform, before: transform.inverse == nil ? before : nil)
    }

    /// Makes the picture exactly `block` (size and pixels), without
    /// recording. Returns `false` and changes nothing if the size is invalid.
    @discardableResult
    func replaceAll(with block: PixelBlock) -> Bool {
        guard setSize(width: block.width, height: block.height, fill: .white) else { return false }
        return restore(block.pixels, in: bounds)
    }
}

nonisolated extension PixelMask {
    /// The mask after `transform`; resize and skew keep the pixels that are
    /// at least half covered. `nil` in the same cases as for `PixelBlock`.
    func transformed(_ transform: ImageTransform) -> PixelMask? {
        let ink = PixelColor.black, empty = PixelColor.transparent
        var pixels: [UInt8] = []
        pixels.reserveCapacity(width * height * 4)
        for bit in bits {
            let color = bit ? ink : empty
            pixels.append(contentsOf: [color.r, color.g, color.b, color.a])
        }
        var operation = transform
        if case .skew(let h, let v, _) = transform {
            operation = .skew(horizontal: h, vertical: v, background: empty)
        }
        guard let block = PixelBlock(width: width, height: height, pixels: pixels),
              let result = block.transformed(operation)
        else { return nil }
        let newBits = (0..<result.width * result.height).map { result.pixels[$0 * 4 + 3] >= 128 }
        return PixelMask(width: result.width, height: result.height, bits: newBits)
    }
}

/// For the exact transforms (rotate, flip, crop): the result size and the
/// source pixel of every result pixel.
nonisolated private struct IndexMap {
    let width: Int
    let height: Int
    let source: (Int, Int) -> (x: Int, y: Int)

    init?(_ transform: ImageTransform, width w: Int, height h: Int) {
        switch transform {
        case .rotateRight:
            (width, height) = (h, w)
            source = { x, y in (y, h - 1 - x) }
        case .rotateLeft:
            (width, height) = (h, w)
            source = { x, y in (w - 1 - y, x) }
        case .rotate180:
            (width, height) = (w, h)
            source = { x, y in (w - 1 - x, h - 1 - y) }
        case .flipHorizontal:
            (width, height) = (w, h)
            source = { x, y in (w - 1 - x, y) }
        case .flipVertical:
            (width, height) = (w, h)
            source = { x, y in (x, h - 1 - y) }
        case .crop(let rect):
            guard !rect.isEmpty, PixelRect(x: 0, y: 0, width: w, height: h).contains(rect) else { return nil }
            (width, height) = (rect.width, rect.height)
            source = { x, y in (rect.x + x, rect.y + y) }
        case .resize, .skew, .replace:
            return nil
        }
    }
}
