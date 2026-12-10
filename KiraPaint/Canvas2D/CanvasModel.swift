//
//  CanvasModel.swift
//  KiraPaint
//
//  The 2D picture of the document: the bitmap and its undo history. The size
//  is observable so the SwiftUI layout follows resizes, including undo/redo.
//

import Observation

@Observable
final class CanvasModel {
    /// Fixed default canvas size (owner decision; it never follows the window).
    static let defaultWidth = 800
    static let defaultHeight = 600

    /// The pixels. Changed only through the bitmap's own API (invariant 1).
    @ObservationIgnored let bitmap: Bitmap
    @ObservationIgnored private var undoStack = UndoStack()

    private(set) var width: Int
    private(set) var height: Int

    /// `true` while the canvas shows a selection; set by the canvas view.
    var hasSelection = false
    /// Runs a ribbon command on the canvas view, which knows the selection;
    /// set by the canvas view.
    @ObservationIgnored var commandHandler: ((CanvasCommand) -> Void)?

    /// Returns `nil` if the size is invalid or the bitmap cannot be allocated.
    init?(width: Int = CanvasModel.defaultWidth, height: Int = CanvasModel.defaultHeight) {
        guard let bitmap = Bitmap(width: width, height: height) else { return nil }
        self.bitmap = bitmap
        self.width = width
        self.height = height
    }

    /// Asks the canvas view to run `command` (e.g. a ribbon button).
    func perform(_ command: CanvasCommand) {
        commandHandler?(command)
    }

    /// Records a finished drawing operation as one undo step.
    func commit(_ step: UndoStep) {
        undoStack.push(step)
    }

    /// Resizes the canvas as one undo step; a new area is white.
    /// Returns `false` if the size is unchanged or invalid.
    @discardableResult
    func resize(width newWidth: Int, height newHeight: Int) -> Bool {
        guard let step = bitmap.resize(width: newWidth, height: newHeight, fill: .white) else { return false }
        undoStack.push(step)
        syncSize()
        return true
    }

    /// Transforms the whole picture as one undo step (crop, rotate, flip,
    /// resize, skew). Returns `false` if the transform is not possible.
    @discardableResult
    func apply(_ transform: ImageTransform) -> Bool {
        guard let step = bitmap.apply(transform) else { return false }
        undoStack.push(step)
        syncSize()
        return true
    }

    /// Returns `true` if a step was undone.
    @discardableResult
    func undo() -> Bool {
        let done = undoStack.undo(on: bitmap)
        syncSize()
        return done
    }

    /// Returns `true` if a step was redone.
    @discardableResult
    func redo() -> Bool {
        let done = undoStack.redo(on: bitmap)
        syncSize()
        return done
    }

    private func syncSize() {
        width = bitmap.width
        height = bitmap.height
    }
}

/// Ribbon commands that work on the selection or the whole picture.
enum CanvasCommand: Equatable {
    /// Paint's Crop: the canvas becomes the selection.
    case crop
    /// Rotate, flip, resize or skew the selection, or else the whole picture.
    case transform(ImageTransform)
}
