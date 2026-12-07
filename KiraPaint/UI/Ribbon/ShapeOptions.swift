//
//  ShapeOptions.swift
//  KiraPaint
//
//  Paint's Outline and Fill menus of the Shapes group.
//

import SwiftUI

struct ShapeOptions: View {
    @Environment(DocumentState.self) private var document

    var body: some View {
        @Bindable var document = document
        Grid(alignment: .leading, horizontalSpacing: 6, verticalSpacing: 4) {
            GridRow {
                Text("Outline")
                Picker("Outline", selection: $document.shapeOutline) {
                    ForEach(ShapeOutline.allCases, id: \.self) { option in
                        Text(option.title).tag(option)
                    }
                }
                .help("Outline of the shape")
            }
            GridRow {
                Text("Fill")
                Picker("Fill", selection: $document.shapeFill) {
                    ForEach(ShapeFill.allCases, id: \.self) { option in
                        Text(option.title).tag(option)
                    }
                }
                .help("Fill of the shape (the other color)")
            }
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .font(.system(size: 11))
        .foregroundStyle(Theme.textPrimary)
        .frame(width: 160)
    }
}
