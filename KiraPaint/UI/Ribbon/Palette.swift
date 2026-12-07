//
//  Palette.swift
//  KiraPaint
//
//  The 20 drawing colors (data, not theme tokens). See ui-context.md.
//

import SwiftUI

struct PaletteColor: Identifiable {
    let name: String
    let color: PixelColor
    var id: String { name }

    init(_ name: String, _ hex: UInt32) {
        self.name = name
        self.color = PixelColor(
            r: UInt8((hex >> 16) & 0xFF),
            g: UInt8((hex >> 8) & 0xFF),
            b: UInt8(hex & 0xFF)
        )
    }
}

enum Palette {
    /// Two rows of ten colors, as in Paint's default palette.
    static let rows: [[PaletteColor]] = [
        [
            PaletteColor("Black", 0x000000), PaletteColor("Gray", 0x7F7F7F),
            PaletteColor("Dark red", 0x880015), PaletteColor("Red", 0xED1C24),
            PaletteColor("Orange", 0xFF7F27), PaletteColor("Yellow", 0xFFF200),
            PaletteColor("Green", 0x22B14C), PaletteColor("Turquoise", 0x00A2E8),
            PaletteColor("Indigo", 0x3F48CC), PaletteColor("Purple", 0xA349A4),
        ],
        [
            PaletteColor("White", 0xFFFFFF), PaletteColor("Light gray", 0xC3C3C3),
            PaletteColor("Brown", 0xB97A57), PaletteColor("Rose", 0xFFAEC9),
            PaletteColor("Gold", 0xFFC90E), PaletteColor("Light yellow", 0xEFE4B0),
            PaletteColor("Lime", 0xB5E61D), PaletteColor("Light turquoise", 0x99D9EA),
            PaletteColor("Blue-gray", 0x7092BE), PaletteColor("Lavender", 0xC8BFE7),
        ],
    ]

    static var all: [PaletteColor] { rows.flatMap { $0 } }
}

extension Color {
    /// Shows a bitmap color (e.g. color 1/2 or a palette swatch) in SwiftUI.
    init(_ pixel: PixelColor) {
        self.init(
            .sRGB,
            red: Double(pixel.r) / 255,
            green: Double(pixel.g) / 255,
            blue: Double(pixel.b) / 255
        )
    }
}
