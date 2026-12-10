//
//  Clipboard.swift
//  KiraPaint
//
//  Copying and pasting pictures through the Mac clipboard, so they can go
//  to and come from other apps (as in Paint).
//

import AppKit
import ImageIO

enum Clipboard {
    /// Puts `block` on the clipboard as PNG and TIFF (some apps only read
    /// TIFF). Returns `false` if the image could not be made.
    @discardableResult
    static func copy(_ block: PixelBlock, to pasteboard: NSPasteboard = .general) -> Bool {
        guard let bitmap = Bitmap.make(from: block),
              let image = bitmap.makeImage(),
              let png = try? ImageFile.pngData(from: bitmap),
              let tiff = NSBitmapImageRep(cgImage: image).tiffRepresentation
        else { return false }
        pasteboard.clearContents()
        pasteboard.setData(png, forType: .png)
        pasteboard.setData(tiff, forType: .tiff)
        return true
    }

    /// Pictures with a side above this are refused before decoding, so a
    /// huge clipboard picture cannot use up the memory.
    static let maxDecodedSide = 20_000

    /// The clipboard picture as pixels on white, at most 4000 × 4000 (larger
    /// pictures are cut off), or `nil` if the clipboard holds no picture or
    /// one with a side above `maxDecodedSide`.
    static func pastedBlock(from pasteboard: NSPasteboard = .general) -> PixelBlock? {
        guard let image = pastedImage(from: pasteboard) else { return nil }
        return Bitmap.whiteBackedBlock(from: image)
    }

    /// The first PNG or TIFF picture on the clipboard at its full pixel size.
    private static func pastedImage(from pasteboard: NSPasteboard) -> CGImage? {
        for type in [NSPasteboard.PasteboardType.png, .tiff] {
            guard let data = pasteboard.data(forType: type),
                  let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let width = properties[kCGImagePropertyPixelWidth] as? Int,
                  let height = properties[kCGImagePropertyPixelHeight] as? Int,
                  (1...maxDecodedSide).contains(width),
                  (1...maxDecodedSide).contains(height),
                  let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
            else { continue }
            return image
        }
        return nil
    }
}
