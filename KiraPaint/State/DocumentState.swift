//
//  DocumentState.swift
//  KiraPaint
//
//  Single source of truth for tool, colors and mode (architecture invariant 3).
//

import Foundation
import Observation

@Observable
final class DocumentState {
    var tool: ToolKind = .pencil
    var colors: ColorPair = .standard
    /// The palette's third row, filled by Edit colors.
    var customColors = CustomColors()
    /// Brush/pencil size in pixels.
    var brushSize: Int = 1
    /// Outline and fill of the shape tools; Paint starts with a solid
    /// outline and no fill.
    var shapeOutline: ShapeOutline = .solid
    var shapeFill: ShapeFill = .none
    /// The arrow the Shapes group's arrow button draws (and shows).
    var arrowDirection: ArrowDirection = .right
    /// Font and size of the Text tool.
    var textStyle: TextStyle = .standard
    /// Rectangular or free-form, chosen in the Select button's menu.
    var selectionShape: SelectionShape = .rectangle
    var mode: EditorMode = .twoD
    /// Zoom of the 2D canvas; 1 = 100 %. See `Zoom` for the levels.
    var zoom: Double = 1
    /// View menu switches.
    var showsRulers = false
    var showsGridlines = false
    var showsStatusBar = true
    /// `true` when the picture has changes that are not saved yet.
    var isDirty = false
    /// The file the picture was last saved to; `nil` until the first save.
    var fileURL: URL?

    /// The window title as in Paint: the file name ("Untitled" before the
    /// first save), with a leading * while there are unsaved changes.
    var windowTitle: String {
        "\(isDirty ? "*" : "")\(fileURL?.lastPathComponent ?? "Untitled") - KiraPaint"
    }
}
