//
//  ColorPair.swift
//  KiraPaint
//
//  Color 1 and color 2 as in Windows 11 Paint.
//

/// Color 1 is used by left click, color 2 by right click and Ctrl+click.
struct ColorPair: Equatable, Sendable {
    var color1: PixelColor
    var color2: PixelColor

    /// Paint's defaults: black foreground, white background.
    static let standard = ColorPair(color1: .black, color2: .white)
}
