//
//  DocumentStateTests.swift
//  KiraPaintTests
//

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
        #expect(state.mode == .twoD)
        #expect(!state.isDirty)
        #expect(state.fileURL == nil)
    }

    @Test func defaultBrushSizeIsOneOfTheOfferedSizes() {
        #expect(SizePicker.sizes.contains(DocumentState().brushSize))
        #expect(SizePicker.sizes == SizePicker.sizes.sorted())
    }
}
