//
//  ImageReadTests.swift
//  KiraPaintTests
//

import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import KiraPaint

struct ImageReadTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)

    /// A fresh temporary folder for one test.
    private func makeFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("KiraPaintTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func makeBitmap() throws -> Bitmap {
        let bitmap = try #require(Bitmap(width: 12, height: 8))
        bitmap.fill(rect: PixelRect(x: 2, y: 2, width: 4, height: 4), color: red)
        return bitmap
    }

    @Test(arguments: [ImageFormat.png, .bmp])
    func losslessFormatsRoundTripExactly(format: ImageFormat) throws {
        let folder = try makeFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let bitmap = try makeBitmap()
        let url = folder.appendingPathComponent("picture.\(format.rawValue)")
        try ImageFile.write(bitmap, to: url, format: format)
        let loaded = try ImageFile.read(from: url)
        #expect(!loaded.wasShrunk)
        #expect(loaded.block == bitmap.copyBlock(bitmap.bounds))
    }

    @Test func jpegRoundTripIsClose() throws {
        let folder = try makeFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let bitmap = try makeBitmap()
        let url = folder.appendingPathComponent("picture.jpg")
        try ImageFile.write(bitmap, to: url, format: .jpeg)
        let loaded = try ImageFile.read(from: url)
        #expect(loaded.block.width == 12 && loaded.block.height == 8)
        let corner = try #require(loaded.block.pixel(x: 11, y: 7))
        #expect(corner.r > 230 && corner.g > 230 && corner.b > 230)     // still white-ish
    }

    @Test func formatComesFromTheExtension() {
        #expect(ImageFormat(url: URL(fileURLWithPath: "/a/b.PNG")) == .png)
        #expect(ImageFormat(url: URL(fileURLWithPath: "/a/b.jpeg")) == .jpeg)
        #expect(ImageFormat(url: URL(fileURLWithPath: "/a/b.jpg")) == .jpeg)
        #expect(ImageFormat(url: URL(fileURLWithPath: "/a/b.bmp")) == .bmp)
        #expect(ImageFormat(url: URL(fileURLWithPath: "/a/b.txt")) == nil)
    }

    @Test func notAPictureIsRefused() throws {
        let folder = try makeFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("notes.png")
        try Data("hello".utf8).write(to: url)
        #expect(throws: ImageFileError.self) { try ImageFile.read(from: url) }
        #expect(throws: ImageFileError.self) { try ImageFile.read(from: folder.appendingPathComponent("missing.png")) }
    }

    @Test func largePictureIsShrunkKeepingItsProportions() throws {
        let folder = try makeFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        // A 4400 × 1100 picture: 4400 is the longest side.
        let url = folder.appendingPathComponent("wide.png")
        try writeLargePNG(width: 4400, height: 1100, to: url)
        let loaded = try ImageFile.read(from: url)
        #expect(loaded.wasShrunk)
        #expect(loaded.block.width == 4000)
        #expect(loaded.block.height == 1000)
        #expect(loaded.block.pixel(x: 2000, y: 500) == red)
    }

    /// Writes a red PNG larger than a bitmap may be, straight with Core Graphics.
    private func writeLargePNG(width: Int, height: Int, to url: URL) throws {
        let context = try #require(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try #require(context.makeImage())
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
    }
}
