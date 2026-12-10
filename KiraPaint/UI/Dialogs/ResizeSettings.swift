//
//  ResizeSettings.swift
//  KiraPaint
//
//  The values of Paint's Resize and Skew dialog and the rules between
//  them (percent or pixels, maintain aspect ratio, limits).
//

nonisolated struct ResizeSettings: Equatable, Sendable {
    /// Skew angles are limited to this many degrees either way.
    static let maxSkew = 89

    /// Size of the selection or picture when the dialog opened.
    let originalWidth: Int
    let originalHeight: Int

    private(set) var byPercentage = true
    /// Percent or pixels, depending on `byPercentage`.
    private(set) var horizontal = 100
    private(set) var vertical = 100
    var maintainsAspectRatio = true
    private(set) var skewHorizontal = 0
    private(set) var skewVertical = 0

    init(width: Int, height: Int) {
        originalWidth = max(width, 1)
        originalHeight = max(height, 1)
    }

    /// Switches between percent and pixels, keeping the same target size.
    mutating func setByPercentage(_ percent: Bool) {
        guard percent != byPercentage else { return }
        let size = targetSize
        byPercentage = percent
        if percent {
            horizontal = Int((Double(size.width) * 100 / Double(originalWidth)).rounded())
            vertical = Int((Double(size.height) * 100 / Double(originalHeight)).rounded())
        } else {
            (horizontal, vertical) = size
        }
    }

    /// Sets the horizontal value; with the aspect ratio kept, the vertical
    /// value follows.
    mutating func setHorizontal(_ value: Int) {
        horizontal = max(value, 1)
        guard maintainsAspectRatio else { return }
        vertical = byPercentage
            ? horizontal
            : max(1, Int((Double(horizontal) * Double(originalHeight) / Double(originalWidth)).rounded()))
    }

    /// Sets the vertical value; with the aspect ratio kept, the horizontal
    /// value follows.
    mutating func setVertical(_ value: Int) {
        vertical = max(value, 1)
        guard maintainsAspectRatio else { return }
        horizontal = byPercentage
            ? vertical
            : max(1, Int((Double(vertical) * Double(originalWidth) / Double(originalHeight)).rounded()))
    }

    mutating func setSkewHorizontal(_ degrees: Int) {
        skewHorizontal = min(max(degrees, -Self.maxSkew), Self.maxSkew)
    }

    mutating func setSkewVertical(_ degrees: Int) {
        skewVertical = min(max(degrees, -Self.maxSkew), Self.maxSkew)
    }

    /// The new size in pixels, each side within 1...4000.
    var targetSize: (width: Int, height: Int) {
        func clamp(_ value: Int) -> Int { min(max(value, 1), Bitmap.maxDimension) }
        guard byPercentage else { return (clamp(horizontal), clamp(vertical)) }
        return (
            clamp(Int((Double(originalWidth) * Double(horizontal) / 100).rounded())),
            clamp(Int((Double(originalHeight) * Double(vertical) / 100).rounded()))
        )
    }

    /// `true` when OK would change nothing.
    var isUnchanged: Bool {
        targetSize == (originalWidth, originalHeight) && skewHorizontal == 0 && skewVertical == 0
    }
}
