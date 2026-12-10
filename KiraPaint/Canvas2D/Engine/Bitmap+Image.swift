//
//  Bitmap+Image.swift
//  KiraPaint
//
//  Drawing a whole image into the bitmap, e.g. a picture from the clipboard.
//  No AppKit/SwiftUI imports.
//

import CoreGraphics

nonisolated extension Bitmap {
    /// Draws `image` pixel for pixel (no scaling or smoothing) with its
    /// top-left corner at `origin`, over the existing pixels: transparent
    /// parts of the image let the bitmap show through. Parts outside the
    /// bitmap are cut off. Returns the changed rectangle, or `nil` if the
    /// image lies completely outside.
    @discardableResult
    func draw(_ image: CGImage, at origin: PixelPoint) -> PixelRect? {
        let placed = PixelRect(x: origin.x, y: origin.y, width: image.width, height: image.height)
        guard let area = placed.intersection(bounds) else { return nil }
        let bitmapHeight = height
        drawWithContext(in: area) { context in
            context.interpolationQuality = .none
            context.draw(
                image,
                in: CGRect(x: origin.x, y: bitmapHeight - placed.maxY, width: image.width, height: image.height)
            )
        }
        return area
    }

    /// A bitmap with the content of `block`, e.g. to turn a selection into
    /// an image for the clipboard. Returns `nil` if the block is larger than
    /// `maxDimension` or cannot be allocated.
    static func make(from block: PixelBlock) -> Bitmap? {
        guard let bitmap = Bitmap(width: block.width, height: block.height) else { return nil }
        bitmap.draw(block, at: PixelPoint(x: 0, y: 0))
        return bitmap
    }

    /// The pixels of `image` laid over white (transparent parts become
    /// white), cut to `maxDimension` × `maxDimension` from the top-left
    /// corner. Returns `nil` if the image is empty or cannot be drawn.
    static func whiteBackedBlock(from image: CGImage) -> PixelBlock? {
        let width = min(image.width, maxDimension)
        let height = min(image.height, maxDimension)
        guard let bitmap = Bitmap(width: width, height: height, fill: .white) else { return nil }
        bitmap.draw(image, at: PixelPoint(x: 0, y: 0))
        return bitmap.copyBlock(bitmap.bounds)
    }
}
