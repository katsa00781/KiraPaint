//
//  SelectButton.swift
//  KiraPaint
//
//  Paint's Select button with its small menu: Rectangular selection or
//  Free-form selection. Choosing from the menu also selects the tool.
//

import SwiftUI

struct SelectButton: View {
    @Environment(DocumentState.self) private var document

    var body: some View {
        HStack(spacing: 0) {
            ToolButton(
                title: document.selectionShape.title,
                systemImage: document.selectionShape == .rectangle ? "rectangle.dashed" : "lasso",
                isSelected: document.tool == .select
            ) {
                document.tool = .select
            }
            Menu {
                Picker("Selection shape", selection: shapeBinding) {
                    ForEach(SelectionShape.allCases, id: \.self) { shape in
                        Text(shape.title).tag(shape)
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
            .help("Selection shape")
        }
    }

    private var shapeBinding: Binding<SelectionShape> {
        Binding(
            get: { document.selectionShape },
            set: { shape in
                document.selectionShape = shape
                document.tool = .select
            }
        )
    }
}
