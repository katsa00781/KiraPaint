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

    /// The selection as shown on the canvas, `nil` without one; set by the
    /// canvas view.
    var selectionRect: PixelRect?
    var hasSelection: Bool { selectionRect != nil }
    /// The picture pixel under the mouse, `nil` when the mouse is outside
    /// the picture; set by the canvas view, shown in the status bar.
    var cursorPoint: PixelPoint?
    /// `true` while the Resize and Skew dialog is open (Ctrl+W or the
    /// ribbon button).
    var showsResizeDialog = false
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

    /// Shows `block` as a new picture (New, Open): the old picture and its
    /// undo history are gone. Returns `false` and changes nothing if the
    /// block's size is invalid.
    @discardableResult
    func load(_ block: PixelBlock) -> Bool {
        guard bitmap.replaceAll(with: block) else { return false }
        undoStack.removeAll()
        selectionRect = nil
        syncSize()
        return true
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

/// Ribbon and menu commands that the canvas view carries out.
enum CanvasCommand: Equatable {
    // File menu
    case newPicture
    case open
    case save
    case saveAs
    // Edit menu
    case undo
    case redo
    case cut
    case copy
    case paste
    case selectAll
    /// Fills the selection with color 2 (the Delete key).
    case delete
    // Image group
    /// Paint's Crop: the canvas becomes the selection.
    case crop
    /// Rotate, flip, resize or skew the selection, or else the whole picture.
    case transform(ImageTransform)
    /// Opens the Resize and Skew dialog (Ctrl+W or the ribbon button).
    case openResizeDialog
    /// The Resize and Skew dialog's OK: resize to the size, then skew by the
    /// angles in degrees, as one change.
    case resizeAndSkew(width: Int, height: Int, horizontal: Double, vertical: Double)
}
