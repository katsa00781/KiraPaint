//
//  PaletteTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct PaletteTests {

    @Test func hasTwentyDistinctColorsInTwoRowsOfTen() {
        #expect(Palette.rows.count == 2)
        #expect(Palette.rows.allSatisfy { $0.count == 10 })
        #expect(Set(Palette.all.map(\.name)).count == 20)
        #expect(Set(Palette.all.map { [$0.color.r, $0.color.g, $0.color.b] }).count == 20)
    }

    @Test func colorsAreOpaqueAndMatchTheirHexValues() throws {
        #expect(Palette.all.allSatisfy { $0.color.a == 255 })
        #expect(Palette.rows[0][0].color == .black)
        #expect(Palette.rows[1][0].color == .white)
        let red = try #require(Palette.all.first { $0.name == "Red" })
        #expect(red.color == PixelColor(r: 0xED, g: 0x1C, b: 0x24))
    }
}
