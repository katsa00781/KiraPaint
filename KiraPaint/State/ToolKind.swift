//
//  ToolKind.swift
//  KiraPaint
//
//  The tools the user can pick. Cases are added as tools are implemented.
//

enum ToolKind: Equatable, Sendable {
    case pencil
    case brush
    case eraser
    case fill
    case colorPicker
    case shape(ShapeKind)
    /// Paint's curve; in the Shapes group, but drawn in three strokes.
    case curve
    /// Paint's text box.
    case text
    /// Paint's selection (Image group); rectangular or free-form as set in
    /// `DocumentState.selectionShape`.
    case select
}

/// Whether the 2D canvas or the 3D scene is shown. Switching never discards
/// the 2D bitmap (architecture invariant 3).
enum EditorMode: Equatable, Sendable {
    case twoD
    case threeD
}
