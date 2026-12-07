//
//  SizePicker.swift
//  KiraPaint
//
//  Chooses the line thickness. Like Paint's Size button it shows sample
//  lines instead of numbers, so a child sees what it gets.
//

import SwiftUI

struct SizePicker: View {
    /// Paint's four sizes (provisional, see ui-context.md).
    static let sizes = [1, 3, 5, 8]

    @Environment(DocumentState.self) private var document
    @State private var isOpen = false

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: 8) {
                LineSample(thickness: document.brushSize)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textMuted)
            }
            .padding(.horizontal, 8)
            .frame(width: 100, height: 28)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Theme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .help("Line size: \(document.brushSize) px")
        .accessibilityLabel("Line size")
        .accessibilityValue("\(document.brushSize) pixels")
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            VStack(spacing: 4) {
                ForEach(Self.sizes, id: \.self) { size in
                    option(size)
                }
            }
            .padding(8)
        }
    }

    private func option(_ size: Int) -> some View {
        let isSelected = document.brushSize == size
        return Button {
            document.brushSize = size
            isOpen = false
        } label: {
            LineSample(thickness: size)
                .frame(width: 96, height: 28)
                .background(isSelected ? Theme.accent.opacity(0.25) : .clear)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isSelected ? Theme.accent : .clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help("\(size) px")
        .accessibilityLabel("Line size \(size) pixels")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// A horizontal line drawn at the real thickness in pixels.
private struct LineSample: View {
    let thickness: Int

    var body: some View {
        Rectangle()
            .fill(Theme.textPrimary)
            .frame(width: 56, height: CGFloat(thickness))
    }
}
