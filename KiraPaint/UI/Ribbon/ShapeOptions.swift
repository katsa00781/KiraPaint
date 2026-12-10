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
        // As in Paint: two buttons named Outline and Fill; the menu marks
        // the chosen option with a checkmark.
        VStack(alignment: .leading, spacing: 4) {
            Menu {
                Picker("Outline", selection: $document.shapeOutline) {
                    ForEach(ShapeOutline.allCases, id: \.self) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } label: {
                Text("Outline")
            }
            .help("Outline of the shape: \(document.shapeOutline.title)")
            Menu {
                Picker("Fill", selection: $document.shapeFill) {
                    ForEach(ShapeFill.allCases, id: \.self) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } label: {
                Text("Fill")
            }
            .help("Fill of the shape (the other color): \(document.shapeFill.title)")
        }
        .font(.system(size: 11))
        .foregroundStyle(Theme.textPrimary)
        .frame(width: 110)
    }
}
