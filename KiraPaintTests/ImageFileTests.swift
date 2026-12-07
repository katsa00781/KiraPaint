//
//  ImageFileTests.swift
//  KiraPaintTests
//

import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import KiraPaint

struct ImageFileTests {

    private func makeBitmap() throws -> Bitmap {
        let bitmap = try #require(Bitmap(width: 12, height: 8))
        bitmap.setPixel(x: 3, y: 2, color: PixelColor(r: 255, g: 0, b: 0))
        return bitmap
    }

    /// Decodes PNG data and returns the image.
    private func decode(_ data: Data) throws -> CGImage {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }

    /// Reads one pixel by rendering the image into a fresh 1×1 context.
    private func pixel(of image: CGImage, x: Int, y: Int) throws -> PixelColor {
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let data = try #require(context.data)
        context.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        let p = data.bindMemory(to: UInt8.self, capacity: 4)
        return PixelColor(r: p[0], g: p[1], b: p[2], a: p[3])
    }

    @Test func pngDataHasPNGSignature() throws {
        let data = try ImageFile.pngData(from: makeBitmap())
        #expect(Array(data.prefix(4)) == [0x89, 0x50, 0x4E, 0x47])
    }

    @Test func pngRoundTripKeepsSizeAndPixels() throws {
        let image = try decode(ImageFile.pngData(from: makeBitmap()))
        #expect(image.width == 12)
        #expect(image.height == 8)
        #expect(try pixel(of: image, x: 3, y: 2) == PixelColor(r: 255, g: 0, b: 0))
        #expect(try pixel(of: image, x: 4, y: 2) == .white)
    }

    @Test func writesFileAndReplacesExistingOne() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("KiraPaintTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("picture.png")

        try ImageFile.writePNG(makeBitmap(), to: url)
        let first = try Data(contentsOf: url)
        #expect(try decode(first).width == 12)

        // Saving again replaces the file.
        let bigger = try #require(Bitmap(width: 30, height: 20))
        try ImageFile.writePNG(bigger, to: url)
        #expect(try decode(Data(contentsOf: url)).width == 30)
    }

    @Test func writeToMissingFolderThrowsWriteFailed() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("KiraPaintTests-missing-\(UUID().uuidString)")
            .appendingPathComponent("picture.png")
        let bitmap = try makeBitmap()
        #expect {
            try ImageFile.writePNG(bitmap, to: url)
        } throws: { error in
            guard case ImageFileError.writeFailed = error else { return false }
            return true
        }
    }
}
