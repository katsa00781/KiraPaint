//
//  Theme.swift
//  KiraPaint
//
//  Color tokens from context/ui-context.md. Views use these, never literals.
//

import SwiftUI

enum Theme {
    /// Workspace around the canvas.
    static let bgBase = Color(hex: 0xE9ECEF)
    /// Menu bar, ribbon, status bar.
    static let bgSurface = Color(hex: 0xF7F7F7)
    static let textPrimary = Color(hex: 0x1B1B1B)
    static let textMuted = Color(hex: 0x5F5F5F)
    static let accent = Color(hex: 0x005FB8)
    static let border = Color(hex: 0xD1D1D1)
    static let error = Color(hex: 0xC42B1C)
    static let success = Color(hex: 0x0F7B0F)
}

private extension Color {
    /// Creates an sRGB color from a `0xRRGGBB` value.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
