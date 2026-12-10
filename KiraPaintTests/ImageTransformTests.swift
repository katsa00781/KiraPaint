//
//  ImageTransformTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ImageTransformTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)
    private let blue = PixelColor(r: 0, g: 0, b: 255)
    private let green = PixelColor(r: 0, g: 255, b: 0)

    /// A 3 × 2 block:   R B W
    ///                  G W W
    private func makeBlock() throws -> PixelBlock {
        let bitmap = try #require(Bitmap(width: 3, height: 2))
        bitmap.setPixel(x: 0, y: 0, color: red)
        bitmap.setPixel(x: 1, y: 0, color: blue)
        bitmap.setPixel(x: 0, y: 1, color: green)
        return try #require(bitmap.copyBlock(bitmap.bounds))
    }

    @Test func rotateRightTurnsClockwise() throws {
        let result = try #require(try makeBlock().transformed(.rotateRight))
        // G R
        // W B
        // W W
        #expect(result.width == 2 && result.height == 3)
        #expect(result.pixel(x: 0, y: 0) == green)
        #expect(result.pixel(x: 1, y: 0) == red)
        #expect(result.pixel(x: 1, y: 1) == blue)
        #expect(result.pixel(x: 0, y: 2) == .white)
    }

    @Test func rotateLeftTurnsCounterclockwise() throws {
        let result = try #require(try makeBlock().transformed(.rotateLeft))
        // W W
        // B W
        // R G
        #expect(result.width == 2 && result.height == 3)
        #expect(result.pixel(x: 0, y: 1) == blue)
        #expect(result.pixel(x: 0, y: 2) == red)
        #expect(result.pixel(x: 1, y: 2) == green)
    }

    @Test(arguments: [ImageTransform.rotateRight, .rotateLeft, .rotate180, .flipHorizontal, .flipVertical])
    func inverseRestoresTheBlock(transform: ImageTransform) throws {
        let block = try makeBlock()
        let inverse = try #require(transform.inverse)
        #expect(block.transformed(transform)?.transformed(inverse) == block)
    }

    @Test func flipsAndHalfTurn() throws {
        let block = try makeBlock()
        #expect(block.transformed(.flipHorizontal)?.pixel(x: 2, y: 0) == red)
        #expect(block.transformed(.flipVertical)?.pixel(x: 0, y: 0) == green)
        #expect(block.transformed(.rotate180)?.pixel(x: 2, y: 1) == red)
    }

    @Test func cropKeepsTheRectangle() throws {
        let block = try makeBlock()
        let result = try #require(block.transformed(.crop(PixelRect(x: 1, y: 0, width: 2, height: 1))))
        #expect(result.width == 2 && result.height == 1)
        #expect(result.pixel(x: 0, y: 0) == blue)
        #expect(block.transformed(.crop(PixelRect(x: 2, y: 0, width: 2, height: 1))) == nil)
    }

    @Test func resizeScalesToTheNewSize() throws {
        let block = try #require(Bitmap(width: 4, height: 4, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 4, height: 4)))
        let result = try #require(block.transformed(.resize(width: 10, height: 6)))
        #expect(result.width == 10 && result.height == 6)
        #expect(result.pixel(x: 5, y: 3) == red)
        #expect(block.transformed(.resize(width: 0, height: 6)) == nil)
        #expect(block.transformed(.resize(width: Bitmap.maxDimension + 1, height: 6)) == nil)
    }

    @Test func skewGrowsTheBoxAndFillsCornersWithTheBackground() throws {
        let block = try #require(Bitmap(width: 20, height: 20, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 20, height: 20)))
        let result = try #require(block.transformed(.skew(horizontal: 45, vertical: 0, background: blue)))
        #expect(result.width == 40 && result.height == 20)
        #expect(result.pixel(x: 35, y: 1) == blue)       // top right: empty corner
        #expect(result.pixel(x: 2, y: 18) == blue)       // bottom left: empty corner
        #expect(result.pixel(x: 20, y: 10) == red)       // the middle is the picture
        let none = try #require(block.transformed(.skew(horizontal: 0, vertical: 0, background: blue)))
        #expect(none == block)
    }

    @Test func maskFollowsTheTransform() throws {
        let mask = PixelMask(width: 2, height: 1, bits: [true, false])
        let turned = try #require(mask.transformed(.rotateRight))
        #expect(turned.width == 1 && turned.height == 2)
        #expect(turned.contains(x: 0, y: 0))
        #expect(!turned.contains(x: 0, y: 1))
        let bigger = try #require(mask.transformed(.resize(width: 4, height: 2)))
        #expect(bigger.contains(x: 0, y: 1))
        #expect(!bigger.contains(x: 3, y: 1))
    }

    // MARK: - Whole picture and undo

    @Test func rotatingThePictureSwapsTheSizeAndUndoes() throws {
        let model = try #require(CanvasModel(width: 30, height: 20))
        model.bitmap.setPixel(x: 0, y: 0, color: red)
        #expect(model.apply(.rotateRight))
        #expect(model.width == 20 && model.height == 30)
        #expect(model.bitmap.pixel(x: 19, y: 0) == red)
        #expect(model.undo())
        #expect(model.width == 30 && model.height == 20)
        #expect(model.bitmap.pixel(x: 0, y: 0) == red)
        #expect(model.redo())
        #expect(model.bitmap.pixel(x: 19, y: 0) == red)
    }

    @Test func rotateSavesNoPixelsButCropDoes() throws {
        let bitmap = try #require(Bitmap(width: 10, height: 10))
        #expect(bitmap.apply(.flipHorizontal)?.before == nil)
        #expect(bitmap.apply(.crop(PixelRect(x: 2, y: 2, width: 3, height: 3)))?.before?.width == 10)
    }

    @Test func cropAndResizeUndoRestoreTheOldPicture() throws {
        let model = try #require(CanvasModel(width: 10, height: 10))
        model.bitmap.setPixel(x: 9, y: 9, color: blue)
        #expect(model.apply(.crop(PixelRect(x: 2, y: 3, width: 4, height: 5))))
        #expect(model.width == 4 && model.height == 5)
        #expect(model.apply(.resize(width: 8, height: 10)))
        #expect(model.width == 8 && model.height == 10)
        #expect(model.undo())
        #expect(model.width == 4 && model.height == 5)
        #expect(model.undo())
        #expect(model.width == 10 && model.height == 10)
        #expect(model.bitmap.pixel(x: 9, y: 9) == blue)
        #expect(model.redo())
        #expect(model.width == 4 && model.height == 5)
    }

    @Test func impossibleTransformChangesNothing() throws {
        let model = try #require(CanvasModel(width: 10, height: 10))
        #expect(!model.apply(.crop(PixelRect(x: 8, y: 8, width: 5, height: 5))))
        #expect(!model.apply(.resize(width: 5000, height: 10)))
        #expect(model.width == 10 && !model.undo())
    }

    @Test func replaceCropsToAMovedSelectionAndUndoes() throws {
        let model = try #require(CanvasModel(width: 20, height: 20))
        let block = try #require(Bitmap(width: 3, height: 2, fill: red)?.copyBlock(PixelRect(x: 0, y: 0, width: 3, height: 2)))
        #expect(model.apply(.replace(block)))
        #expect(model.width == 3 && model.height == 2)
        #expect(model.bitmap.pixel(x: 2, y: 1) == red)
        #expect(model.undo())
        #expect(model.width == 20 && model.bitmap.pixel(x: 2, y: 1) == .white)
        #expect(model.redo())
        #expect(model.width == 3 && model.bitmap.pixel(x: 2, y: 1) == red)
    }

    @Test func commandsReachTheHandler() throws {
        let model = try #require(CanvasModel(width: 5, height: 5))
        var received: [CanvasCommand] = []
        model.commandHandler = { received.append($0) }
        model.perform(.crop)
        #expect(received == [.crop])
    }
}
