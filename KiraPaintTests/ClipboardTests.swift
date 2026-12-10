//
//  ClipboardTests.swift
//  KiraPaintTests
//

import AppKit
import Testing
@testable import KiraPaint

struct ClipboardTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)

    /// A private pasteboard, so the tests never touch the real clipboard.
    private func makePasteboard() -> NSPasteboard {
        NSPasteboard(name: NSPasteboard.Name("KiraPaintTests-\(UUID().uuidString)"))
    }

    /// An RGBA image of `width` × `height` filled with `fill`.
    private func makeImage(width: Int, height: Int, fill: CGColor) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(fill)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        return try #require(context.makeImage())
    }

    @Test func drawImagePlacesItPixelForPixel() throws {
        let source = try #require(Bitmap(width: 3, height: 2, fill: red))
        source.setPixel(x: 0, y: 0, color: blue)
        let image = try #require(source.makeImage())
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        #expect(bitmap.draw(image, at: PixelPoint(x: 4, y: 5)) == PixelRect(x: 4, y: 5, width: 3, height: 2))
        #expect(bitmap.pixel(x: 4, y: 5) == blue)            // the top-left stays top-left
        #expect(bitmap.pixel(x: 6, y: 6) == red)
        #expect(bitmap.pixel(x: 7, y: 5) == .white)
        #expect(bitmap.pixel(x: 4, y: 7) == .white)
    }

    @Test func transparentPartsBecomeWhite() throws {
        let image = try makeImage(width: 2, height: 2, fill: CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0))
        let block = try #require(Bitmap.whiteBackedBlock(from: image))
        #expect(block.pixel(x: 1, y: 1) == .white)
    }

    @Test func picturesAreCutToTheMaximumSize() throws {
        let image = try makeImage(width: Bitmap.maxDimension + 5, height: 2, fill: CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
        let block = try #require(Bitmap.whiteBackedBlock(from: image))
        #expect(block.width == Bitmap.maxDimension)
        #expect(block.height == 2)
        #expect(block.pixel(x: Bitmap.maxDimension - 1, y: 1) == red)
    }

    @Test func copyAndPasteRoundTrip() throws {
        let pasteboard = makePasteboard()
        defer { pasteboard.releaseGlobally() }
        let bitmap = try #require(Bitmap(width: 5, height: 4, fill: red))
        bitmap.setPixel(x: 4, y: 3, color: blue)
        let block = try #require(bitmap.copyBlock(bitmap.bounds))
        #expect(Clipboard.copy(block, to: pasteboard))
        #expect(pasteboard.data(forType: .png) != nil)
        #expect(pasteboard.data(forType: .tiff) != nil)
        #expect(Clipboard.pastedBlock(from: pasteboard) == block)
    }

    @Test func emptyClipboardPastesNothing() {
        let pasteboard = makePasteboard()
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.setString("not a picture", forType: .string)
        #expect(Clipboard.pastedBlock(from: pasteboard) == nil)
    }

    @Test func pasteFloatsWithoutLeavingAHole() throws {
        let bitmap = try #require(Bitmap(width: 20, height: 20))
        let context = ToolContext(
            bitmap: bitmap, colors: ColorPair(color1: .black, color2: blue), usesColor2: false, brushSize: 1
        )
        let block = try #require(Bitmap(width: 3, height: 3, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 3, height: 3)))
        var tool = SelectionTool(pasting: block, at: PixelPoint(x: 0, y: 0))
        #expect(tool.hasMoved)
        tool.mouseDown(at: PixelPoint(x: 1, y: 1), context: context)
        tool.mouseUp(at: PixelPoint(x: 11, y: 1), context: context)
        tool.finish(context: context)
        #expect(bitmap.pixel(x: 0, y: 0) == .white)          // no color 2 hole
        #expect(bitmap.pixel(x: 10, y: 0) == red)
        #expect(bitmap.pixel(x: 12, y: 2) == red)
    }

    @Test func unmovedPasteIsPlacedToo() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        let context = ToolContext(
            bitmap: bitmap, colors: ColorPair(color1: .black, color2: blue), usesColor2: false, brushSize: 1
        )
        let block = try #require(Bitmap(width: 2, height: 2, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 2, height: 2)))
        var tool = SelectionTool(pasting: block, at: PixelPoint(x: 0, y: 0))
        #expect(tool.selectedPixels(in: bitmap) == block)
        tool.finish(context: context)
        #expect(bitmap.pixel(x: 1, y: 1) == red)
    }

    @Test func copiedSelectionIsTheSelectedArea() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        bitmap.setPixel(x: 3, y: 3, color: red)
        let context = ToolContext(
            bitmap: bitmap, colors: ColorPair(color1: .black, color2: blue), usesColor2: false, brushSize: 1
        )
        var tool = SelectionTool()
        tool.mouseDown(at: PixelPoint(x: 3, y: 3), context: context)
        tool.mouseUp(at: PixelPoint(x: 5, y: 4), context: context)
        let pixels = try #require(tool.selectedPixels(in: bitmap))
        #expect(pixels.width == 3 && pixels.height == 2)
        #expect(pixels.pixel(x: 0, y: 0) == red)
    }
}
