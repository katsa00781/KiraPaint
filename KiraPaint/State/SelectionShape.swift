//
//  SelectionShape.swift
//  KiraPaint
//
//  The two kinds of selection in the Select button's menu, as in Paint.
//

nonisolated enum SelectionShape: Equatable, Sendable, CaseIterable {
    case rectangle
    case freeForm

    var title: String {
        switch self {
        case .rectangle: "Rectangular selection"
        case .freeForm: "Free-form selection"
        }
    }
}
