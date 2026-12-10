//
//  ArrowButton.swift
//  KiraPaint
//
//  One button for Paint's four arrow shapes, with a small menu to choose the
//  direction (keeps the ribbon narrow). Choosing from the menu also selects
//  the tool; the button shows the last chosen arrow.
//

import SwiftUI

struct ArrowButton: View {
    @Environment(DocumentState.self) private var document

    var body: some View {
        HStack(spacing: 0) {
            ToolButton(
                title: document.arrowDirection.title,
                systemImage: document.arrowDirection.systemImage,
                isSelected: document.tool == .shape(.arrow(document.arrowDirection))
            ) {
                document.tool = .shape(.arrow(document.arrowDirection))
            }
            Menu {
                Picker("Arrow", selection: directionBinding) {
                    ForEach(ArrowDirection.allCases, id: \.self) { direction in
                        Label(direction.title, systemImage: direction.systemImage).tag(direction)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } label: {
                Image(systemName: "chevron.down")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .frame(width: 16, height: 36)
            .help("Arrow direction")
        }
    }

    private var directionBinding: Binding<ArrowDirection> {
        Binding(
            get: { document.arrowDirection },
            set: { direction in
                document.arrowDirection = direction
                document.tool = .shape(.arrow(direction))
            }
        )
    }
}

private extension ArrowDirection {
    var title: String {
        switch self {
        case .right: "Right arrow"
        case .left: "Left arrow"
        case .up: "Up arrow"
        case .down: "Down arrow"
        }
    }

    var systemImage: String {
        switch self {
        case .right: "arrowshape.right"
        case .left: "arrowshape.left"
        case .up: "arrowshape.up"
        case .down: "arrowshape.down"
        }
    }
}
