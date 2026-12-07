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
}

/// Whether the 2D canvas or the 3D scene is shown. Switching never discards
/// the 2D bitmap (architecture invariant 3).
enum EditorMode: Equatable, Sendable {
    case twoD
    case threeD
}
