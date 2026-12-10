//
//  TextBar.swift
//  KiraPaint
//
//  Paint's text formatting row: shown under the ribbon while the Text tool
//  is selected. Font and size apply to the whole open text box.
//

import AppKit
import SwiftUI

struct TextBar: View {
    @Environment(DocumentState.self) private var document

    /// The font families installed on the Mac, read once.
    private static let fontFamilies = NSFontManager.shared.availableFontFamilies

    var body: some View {
        @Bindable var document = document
        HStack(spacing: 8) {
            Picker("Font", selection: $document.textStyle.fontFamily) {
                ForEach(Self.fontFamilies, id: \.self) { family in
                    Text(family).tag(family)
                }
            }
            .frame(width: 200)
            .help("Font")
            Picker("Size", selection: $document.textStyle.pointSize) {
                ForEach(TextStyle.pointSizes, id: \.self) { size in
                    Text("\(size)").tag(size)
                }
            }
            .frame(width: 70)
            .help("Font size")
            Spacer(minLength: 0)
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .font(.system(size: 11))
        .foregroundStyle(Theme.textPrimary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.bgSurface)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.border)
                .frame(height: 1)
        }
    }
}

#Preview {
    TextBar()
        .environment(DocumentState())
}
