//
//  Ribbon.swift
//  KiraPaint
//
//  The ribbon with its groups in Windows Paint order. Groups for features
//  that do not exist yet (Brushes) are added with those tools.
//

import SwiftUI

struct Ribbon: View {
    @Environment(DocumentState.self) private var document
    /// The picture, for the Image group's commands; `nil` if it could not
    /// be created.
    let canvas: CanvasModel?

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            RibbonGroup(label: "Image") {
                HStack(alignment: .top, spacing: 4) {
                    SelectButton()
                    ImageCommands(canvas: canvas)
                }
            }
            RibbonGroup(label: "Tools") {
                HStack(spacing: 2) {
                    ToolButton(
                        title: "Pencil",
                        systemImage: "pencil",
                        isSelected: document.tool == .pencil
                    ) {
                        document.tool = .pencil
                    }
                    ToolButton(
                        title: "Brush",
                        systemImage: "paintbrush.fill",
                        isSelected: document.tool == .brush
                    ) {
                        document.tool = .brush
                    }
                    ToolButton(
                        title: "Eraser",
                        systemImage: "eraser",
                        isSelected: document.tool == .eraser
                    ) {
                        document.tool = .eraser
                    }
                    ToolButton(
                        title: "Fill with color",
                        systemImage: "drop.fill",
                        isSelected: document.tool == .fill
                    ) {
                        document.tool = .fill
                    }
                    ToolButton(
                        title: "Color picker",
                        systemImage: "eyedropper",
                        isSelected: document.tool == .colorPicker
                    ) {
                        document.tool = .colorPicker
                    }
                    ToolButton(
                        title: "Text",
                        systemImage: "textformat",
                        isSelected: document.tool == .text
                    ) {
                        document.tool = .text
                    }
                }
            }
            RibbonGroup(label: "Shapes") {
                HStack(spacing: 6) {
                    HStack(spacing: 2) {
                        shapeButton(.line, title: "Line", systemImage: "line.diagonal")
                        ToolButton(
                            title: "Curve",
                            systemImage: "point.topleft.down.curvedto.point.bottomright.up",
                            isSelected: document.tool == .curve
                        ) {
                            document.tool = .curve
                        }
                        shapeButton(.rectangle, title: "Rectangle", systemImage: "rectangle")
                        shapeButton(.ellipse, title: "Oval", systemImage: "oval")
                        shapeButton(.triangle, title: "Triangle", systemImage: "triangle")
                        ArrowButton()
                        shapeButton(.star, title: "Five-point star", systemImage: "star")
                    }
                    ShapeOptions()
                }
            }
            RibbonGroup(label: "Size") {
                SizePicker()
            }
            RibbonGroup(label: "Colors") {
                HStack(spacing: 12) {
                    ColorWell(title: "Color 1", color: document.colors.color1, isPrimary: true)
                    ColorWell(title: "Color 2", color: document.colors.color2, isPrimary: false)
                    PaletteView()
                    EditColorsButton()
                }
            }
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(8)
        .background(Theme.bgSurface)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.border)
                .frame(height: 1)
        }
    }

    private func shapeButton(_ shape: ShapeKind, title: String, systemImage: String) -> some View {
        ToolButton(title: title, systemImage: systemImage, isSelected: document.tool == .shape(shape)) {
            document.tool = .shape(shape)
        }
    }
}
