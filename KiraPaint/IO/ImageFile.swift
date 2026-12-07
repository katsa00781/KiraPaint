//
//  ImageFile.swift
//  KiraPaint
//
//  Writing the canvas to an image file with ImageIO. No AppKit/SwiftUI imports.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Why saving a picture failed. `errorDescription` is shown to the user.
nonisolated enum ImageFileError: LocalizedError {
    /// The bitmap could not be turned into PNG data.
    case encodingFailed
    /// The file could not be written (no permission, disk full, missing folder, ...).
    case writeFailed(reason: String)

    var errorDescription: String? {
        switch self {
        case .encodingFailed:
            "The picture could not be converted to a PNG image."
        case .writeFailed(let reason):
            "The picture could not be saved: \(reason)"
        }
    }
}

nonisolated enum ImageFile {

    /// Encodes `bitmap` as PNG data.
    /// Throws `ImageFileError.encodingFailed` if ImageIO cannot create the image.
    static func pngData(from bitmap: Bitmap) throws -> Data {
        guard let image = bitmap.makeImage() else { throw ImageFileError.encodingFailed }

        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, UTType.png.identifier as CFString, 1, nil
        ) else { throw ImageFileError.encodingFailed }

        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw ImageFileError.encodingFailed }
        return data as Data
    }

    /// Saves `bitmap` as a PNG file at `url`, replacing an existing file
    /// atomically (a failed save never leaves a half-written file).
    /// Throws `ImageFileError` on failure.
    static func writePNG(_ bitmap: Bitmap, to url: URL) throws {
        let data = try pngData(from: bitmap)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw ImageFileError.writeFailed(reason: error.localizedDescription)
        }
    }
}
