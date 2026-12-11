//
//  ImageFile.swift
//  KiraPaint
//
//  Reading and writing pictures (PNG, JPEG, BMP) with ImageIO.
//  No AppKit/SwiftUI imports.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The picture formats KiraPaint opens and saves.
nonisolated enum ImageFormat: String, CaseIterable, Sendable {
    case png
    case jpeg
    case bmp

    var contentType: UTType {
        switch self {
        case .png: .png
        case .jpeg: .jpeg
        case .bmp: .bmp
        }
    }

    /// The name shown in the save panel.
    var title: String {
        switch self {
        case .png: "PNG"
        case .jpeg: "JPEG"
        case .bmp: "BMP"
        }
    }

    /// The format of a file name's extension, or `nil` for other files.
    init?(url: URL) {
        guard let type = UTType(filenameExtension: url.pathExtension.lowercased()),
              let format = Self.allCases.first(where: { type.conforms(to: $0.contentType) })
        else { return nil }
        self = format
    }
}

/// Why reading or saving a picture failed. `errorDescription` is shown to
/// the user.
nonisolated enum ImageFileError: LocalizedError {
    /// The bitmap could not be turned into image data.
    case encodingFailed
    /// The file could not be written (no permission, disk full, missing folder, ...).
    case writeFailed(reason: String)
    /// The file is not a readable PNG, JPEG or BMP picture.
    case unreadable

    var errorDescription: String? {
        switch self {
        case .encodingFailed:
            "The picture could not be converted to an image file."
        case .writeFailed(let reason):
            "The picture could not be saved: \(reason)"
        case .unreadable:
            "This file cannot be opened. KiraPaint opens PNG, JPEG and BMP pictures."
        }
    }
}

/// A picture read from a file.
nonisolated struct LoadedImage: Sendable {
    /// The pixels on white, at most `Bitmap.maxDimension` on each side.
    let block: PixelBlock
    /// `true` if the picture was shrunk to fit `Bitmap.maxDimension`.
    let wasShrunk: Bool
}

nonisolated enum ImageFile {

    /// JPEG quality (0...1); high, as Paint's saved JPEGs look clean.
    static let jpegQuality = 0.9

    /// Encodes `bitmap` as PNG data.
    /// Throws `ImageFileError.encodingFailed` if ImageIO cannot create the image.
    static func pngData(from bitmap: Bitmap) throws -> Data {
        try data(from: bitmap, format: .png)
    }

    /// Encodes `bitmap` in `format`.
    /// Throws `ImageFileError.encodingFailed` if ImageIO cannot create the image.
    static func data(from bitmap: Bitmap, format: ImageFormat) throws -> Data {
        guard let image = bitmap.makeImage() else { throw ImageFileError.encodingFailed }

        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, format.contentType.identifier as CFString, 1, nil
        ) else { throw ImageFileError.encodingFailed }

        let options: [CFString: Any] = format == .jpeg
            ? [kCGImageDestinationLossyCompressionQuality: jpegQuality]
            : [:]
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw ImageFileError.encodingFailed }
        return data as Data
    }

    /// Saves `bitmap` as a PNG file at `url`, replacing an existing file
    /// atomically (a failed save never leaves a half-written file).
    /// Throws `ImageFileError` on failure.
    static func writePNG(_ bitmap: Bitmap, to url: URL) throws {
        try write(bitmap, to: url, format: .png)
    }

    /// Saves `bitmap` in `format` at `url`, replacing an existing file
    /// atomically. Throws `ImageFileError` on failure.
    static func write(_ bitmap: Bitmap, to url: URL, format: ImageFormat) throws {
        let data = try data(from: bitmap, format: format)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw ImageFileError.writeFailed(reason: error.localizedDescription)
        }
    }

    /// Reads the picture at `url`. Pictures larger than `Bitmap.maxDimension`
    /// are shrunk to fit, keeping their proportions (decoded at the smaller
    /// size, so a huge photo never fills the memory; a photo's rotation is
    /// applied). Transparent parts become white.
    /// Throws `ImageFileError.unreadable` for anything that is not a readable
    /// picture.
    static func read(from url: URL) throws -> LoadedImage {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              CGImageSourceGetCount(source) > 0,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0
        else { throw ImageFileError.unreadable }

        let limit = Bitmap.maxDimension
        let isTooLarge = width > limit || height > limit
        let image: CGImage?
        if isTooLarge {
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceThumbnailMaxPixelSize: limit,
                kCGImageSourceCreateThumbnailWithTransform: true,
            ]
            image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        } else {
            image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        }
        guard let image, let block = Bitmap.whiteBackedBlock(from: image) else {
            throw ImageFileError.unreadable
        }
        return LoadedImage(block: block, wasShrunk: isTooLarge)
    }
}
