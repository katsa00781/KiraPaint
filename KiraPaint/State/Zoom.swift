//
//  Zoom.swift
//  KiraPaint
//
//  Paint's zoom levels and the steps between them.
//

import Foundation

nonisolated enum Zoom {
    /// The levels of Ctrl+scroll, Ctrl+PageUp/PageDown and the slider.
    static let levels: [Double] = [0.125, 0.25, 0.5, 1, 2, 3, 4, 5, 6, 7, 8]
    static let minimum = 0.125
    static let maximum = 8.0

    /// The next level above `zoom` (also from a pinch value between levels).
    static func zoomedIn(from zoom: Double) -> Double {
        levels.first { $0 > zoom + 1e-9 } ?? maximum
    }

    /// The next level below `zoom`.
    static func zoomedOut(from zoom: Double) -> Double {
        levels.last { $0 < zoom - 1e-9 } ?? minimum
    }

    /// The index in `levels` of the level closest to `zoom` (for the slider).
    static func nearestLevelIndex(to zoom: Double) -> Int {
        levels.indices.min { abs(levels[$0] - zoom) < abs(levels[$1] - zoom) } ?? 0
    }

    /// `zoom` kept within `minimum...maximum` (for the pinch).
    static func clamped(_ zoom: Double) -> Double {
        min(max(zoom, minimum), maximum)
    }

    /// The zoom as Paint shows it, e.g. "12.5%" or "400%".
    static func percentText(_ zoom: Double) -> String {
        let percent = zoom * 100
        return percent.rounded() == percent ? "\(Int(percent))%" : String(format: "%.1f%%", percent)
    }
}
