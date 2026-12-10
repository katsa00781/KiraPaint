//
//  Bitmap+Text.swift
//  KiraPaint
//
//  Paint's text: smoothed lines of text drawn with Core Text.
//  No AppKit/SwiftUI imports.
//

import CoreGraphics
import CoreText
import Foundation

nonisolated extension Bitmap {
    /// The distance between two baselines of `font` in whole pixels.
    static func textLineHeight(for font: CTFont) -> Int {
        let height = CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font)
        return max(1, Int(height.rounded(.up)))
    }

    /// Draws `lines` of text, one below the other, smoothed and with a
    /// transparent background. `origin` is the top-left corner of the first
    /// line; lines are `textLineHeight(for:)` apart and are not wrapped here.
    /// Parts outside the bitmap are clipped. Returns the rectangle that may
    /// have changed, or `nil` — and changes nothing — when every line is
    /// empty or only spaces.
    @discardableResult
    func drawText(_ lines: [String], at origin: PixelPoint, font: CTFont, color: PixelColor) -> PixelRect? {
        guard lines.contains(where: { !$0.allSatisfy(\.isWhitespace) }) else { return nil }

        let attributes: [CFString: Any] = [
            kCTFontAttributeName: font,
            kCTForegroundColorAttributeName: Self.cgColor(of: color)
        ]
        let lineHeight = Self.textLineHeight(for: font)
        let ascent = CTFontGetAscent(font)

        // Lay out every line and find the pixels its glyphs can touch, with a
        // pixel of room for the smoothing.
        var laidOut: [(line: CTLine, baseline: Double)] = []
        var area: PixelRect?
        for (index, text) in lines.enumerated() where !text.allSatisfy(\.isWhitespace) {
            let string = NSAttributedString(string: text, attributes: attributes as [NSAttributedString.Key: Any])
            let line = CTLineCreateWithAttributedString(string)
            let baseline = Double(origin.y + index * lineHeight) + ascent
            laidOut.append((line, baseline))

            let glyphs = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
                .union(CTLineGetBoundsWithOptions(line, []))
            let left = origin.x + Int(glyphs.minX.rounded(.down)) - 1
            let right = origin.x + Int(glyphs.maxX.rounded(.up)) + 1
            let top = Int((baseline - glyphs.maxY).rounded(.down)) - 1
            let bottom = Int((baseline - glyphs.minY).rounded(.up)) + 1
            let lineArea = PixelRect(x: left, y: top, width: right - left, height: bottom - top)
            area = area.map { $0.union(lineArea) } ?? lineArea
        }
        guard let area, let changed = area.intersection(bounds) else { return nil }

        let bitmapHeight = Double(height)
        drawWithContext(in: changed) { context in
            context.setShouldAntialias(true)
            // Subpixel smoothing needs an opaque background; the overlay is not.
            context.setAllowsFontSmoothing(false)
            context.textMatrix = .identity
            for (line, baseline) in laidOut {
                context.textPosition = CGPoint(x: Double(origin.x), y: bitmapHeight - baseline)
                CTLineDraw(line, context)
            }
        }
        return changed
    }

    /// The sRGB color of a (premultiplied) pixel color.
    private static func cgColor(of color: PixelColor) -> CGColor {
        let alpha = Double(color.a) / 255
        func channel(_ value: UInt8) -> Double {
            alpha > 0 ? min(1, Double(value) / 255 / alpha) : 0
        }
        return CGColor(srgbRed: channel(color.r), green: channel(color.g), blue: channel(color.b), alpha: alpha)
    }
}
