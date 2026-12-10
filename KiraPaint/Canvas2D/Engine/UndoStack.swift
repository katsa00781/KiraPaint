//
//  UndoStack.swift
//  KiraPaint
//
//  Undo/redo of drawing operations using dirty-rect snapshots only.
//  No AppKit/SwiftUI imports.
//

/// One undoable operation: drawing in a rectangle, resizing the canvas, or
/// transforming the whole picture.
nonisolated enum UndoEntry: Equatable, Sendable {
    case pixels(UndoStep)
    case resize(ResizeStep)
    case transform(TransformStep)
}

/// Holds up to `maxSteps` undo steps. Each step stores only what one
/// operation changed (architecture invariant 2).
nonisolated struct UndoStack {
    /// Maximum number of undo steps kept (architecture: max 50 steps).
    static let maxSteps = 50

    private(set) var undoSteps: [UndoEntry] = []
    private(set) var redoSteps: [UndoEntry] = []

    var canUndo: Bool { !undoSteps.isEmpty }
    var canRedo: Bool { !redoSteps.isEmpty }

    /// Records a committed drawing operation. Clears the redo history and
    /// drops the oldest step when the limit is exceeded.
    mutating func push(_ step: UndoStep) {
        record(.pixels(step))
    }

    /// Records a committed canvas resize (same rules as the drawing `push`).
    mutating func push(_ step: ResizeStep) {
        record(.resize(step))
    }

    /// Records a whole-picture transform (same rules as the drawing `push`).
    mutating func push(_ step: TransformStep) {
        record(.transform(step))
    }

    private mutating func record(_ entry: UndoEntry) {
        undoSteps.append(entry)
        if undoSteps.count > Self.maxSteps {
            undoSteps.removeFirst(undoSteps.count - Self.maxSteps)
        }
        redoSteps.removeAll()
    }

    /// Reverses the latest step on `bitmap`.
    /// Returns `false` and leaves everything unchanged if there is nothing to
    /// undo or the step does not fit the bitmap.
    @discardableResult
    mutating func undo(on bitmap: Bitmap) -> Bool {
        guard let entry = undoSteps.last, Self.revert(entry, on: bitmap) else { return false }
        undoSteps.removeLast()
        redoSteps.append(entry)
        return true
    }

    /// Re-applies the latest undone step on `bitmap`.
    /// Returns `false` and leaves everything unchanged if there is nothing to
    /// redo or the step does not fit the bitmap.
    @discardableResult
    mutating func redo(on bitmap: Bitmap) -> Bool {
        guard let entry = redoSteps.last, Self.apply(entry, on: bitmap) else { return false }
        redoSteps.removeLast()
        undoSteps.append(entry)
        return true
    }

    /// Forgets all history, e.g. after New or Open.
    mutating func removeAll() {
        undoSteps.removeAll()
        redoSteps.removeAll()
    }

    // MARK: - Private

    private static func revert(_ entry: UndoEntry, on bitmap: Bitmap) -> Bool {
        switch entry {
        case .pixels(let step):
            return bitmap.restore(step.before, in: step.rect)
        case .resize(let step):
            guard bitmap.width == step.newWidth, bitmap.height == step.newHeight,
                  bitmap.setSize(width: step.oldWidth, height: step.oldHeight, fill: step.fill)
            else { return false }
            for area in step.cutOff {
                bitmap.restore(area.pixels, in: area.rect)
            }
            return true
        case .transform(let step):
            if let before = step.before {
                return bitmap.replaceAll(with: before)
            }
            guard let inverse = step.transform.inverse else { return false }
            return bitmap.apply(inverse) != nil
        }
    }

    private static func apply(_ entry: UndoEntry, on bitmap: Bitmap) -> Bool {
        switch entry {
        case .pixels(let step):
            return bitmap.restore(step.after, in: step.rect)
        case .resize(let step):
            guard bitmap.width == step.oldWidth, bitmap.height == step.oldHeight else { return false }
            return bitmap.setSize(width: step.newWidth, height: step.newHeight, fill: step.fill)
        case .transform(let step):
            return bitmap.apply(step.transform) != nil
        }
    }
}
