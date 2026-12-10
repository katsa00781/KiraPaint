//
//  ShapeStyle.swift
//  KiraPaint
//
//  The shapes of the Shapes group and Paint's Outline and Fill options.
//  Cases are added as shapes are implemented.
//

nonisolated enum ShapeKind: Equatable, Sendable {
    case line
    case rectangle
    case ellipse
    case triangle
    case arrow(ArrowDirection)
    case star
}

/// Paint's Outline menu. Only the plain options for now.
nonisolated enum ShapeOutline: Equatable, Sendable, CaseIterable {
    case none
    case solid

    var title: String {
        switch self {
        case .none: "No outline"
        case .solid: "Solid color"
        }
    }
}

/// Paint's Fill menu. Only the plain options for now.
nonisolated enum ShapeFill: Equatable, Sendable, CaseIterable {
    case none
    case solid

    var title: String {
        switch self {
        case .none: "No fill"
        case .solid: "Solid color"
        }
    }
}
