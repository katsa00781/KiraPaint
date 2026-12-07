//
//  ResizeStep.swift
//  KiraPaint
//
//  What undo and redo need to reverse a canvas resize. No AppKit/SwiftUI imports.
//

/// A rectangle of saved pixels.
nonisolated struct SavedArea: Equatable, Sendable {
    let rect: PixelRect
    /// RGBA bytes of `rect`, row by row, no padding.
    let pixels: [UInt8]
}

/// One canvas resize. Only the pixels a shrink cut off are saved, never a
/// copy of the whole canvas.
nonisolated struct ResizeStep: Equatable, Sendable {
    let oldWidth: Int
    let oldHeight: Int
    let newWidth: Int
    let newHeight: Int
    /// Color of the area added when the canvas was enlarged.
    let fill: PixelColor
    /// Old pixels outside the new size (empty when the canvas only grew).
    let cutOff: [SavedArea]
}
