//
//  BitmapImageTests.swift
//  KiraPaintTests
//
//  The canvas shows `Bitmap.makeImage()`, so the image must follow every change.
//

import CoreGraphics
import Testing
@testable import KiraPaint

struct BitmapImageTests {

    /// Reads one pixel of `image` by rendering it into a fresh 1×1 context.
    private func pixel(of image: CGImage, x: Int, y: Int) -> PixelColor? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                  space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ),
              let data = context.data
        else { return nil }
        // Shift the image so that the wanted pixel lands on the 1×1 context.
        context.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        let p = data.bindMemory(to: UInt8.self, capacity: 4)
        return PixelColor(r: p[0], g: p[1], b: p[2], a: p[3])
    }

    @Test func imageShowsPixelsDrawnBeforeCreation() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.setPixel(x: 3, y: 2, color: .black)
        let image = try #require(bitmap.makeImage())
        #expect(pixel(of: image, x: 3, y: 2) == .black)
        #expect(pixel(of: image, x: 4, y: 2) == .white)
    }

    @Test func newImageShowsPixelsDrawnAfterAnEarlierImage() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        let first = try #require(bitmap.makeImage())
        #expect(pixel(of: first, x: 5, y: 5) == .white)

        bitmap.setPixel(x: 5, y: 5, color: .black)
        let second = try #require(bitmap.makeImage())
        #expect(pixel(of: second, x: 5, y: 5) == .black)
    }
}
