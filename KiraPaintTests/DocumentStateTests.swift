//
//  DocumentStateTests.swift
//  KiraPaintTests
//

import Foundation
import Testing
@testable import KiraPaint

struct DocumentStateTests {

    @Test func startsWithPaintDefaults() {
        let state = DocumentState()
        #expect(state.tool == .pencil)
        #expect(state.colors.color1 == .black)
        #expect(state.colors.color2 == .white)
        #expect(state.brushSize == 1)
        #expect(state.shapeOutline == .solid)
        #expect(state.shapeFill == .none)
        #expect(state.arrowDirection == .right)
        #expect(state.textStyle == .standard)
        #expect(state.selectionShape == .rectangle)
        #expect(state.mode == .twoD)
        #expect(!state.isDirty)
        #expect(state.fileURL == nil)
    }

    @Test func defaultBrushSizeIsOneOfTheOfferedSizes() {
        #expect(SizePicker.sizes.contains(DocumentState().brushSize))
        #expect(SizePicker.sizes == SizePicker.sizes.sorted())
    }

    @Test func defaultTextSizeIsOneOfTheOfferedSizes() {
        #expect(TextStyle.pointSizes.contains(TextStyle.standard.pointSize))
        #expect(TextStyle.pointSizes == TextStyle.pointSizes.sorted())
        #expect(TextStyle(fontFamily: "Arial", pointSize: 12).pixelSize == 16)
    }

    @Test func windowTitleShowsTheFileAndUnsavedChanges() {
        let state = DocumentState()
        #expect(state.windowTitle == "Untitled - KiraPaint")
        state.isDirty = true
        #expect(state.windowTitle == "*Untitled - KiraPaint")
        state.fileURL = URL(fileURLWithPath: "/tmp/cat.png")
        state.isDirty = false
        #expect(state.windowTitle == "cat.png - KiraPaint")
    }
}
