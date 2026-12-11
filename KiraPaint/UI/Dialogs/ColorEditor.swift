//
//  ColorEditor.swift
//  KiraPaint
//
//  The values of the Edit colors dialog: hue, saturation and brightness for
//  the color field and slider, kept in step with the RGB and hex fields.
//

import Foundation

nonisolated struct ColorEditor: Equatable, Sendable {
    /// Hue 0..<1 (left to right in the color field).
    private(set) var hue: Double = 0
    /// Saturation 0...1 (1 at the top of the color field).
    private(set) var saturation: Double = 0
    /// Brightness 0...1 (the slider).
    private(set) var brightness: Double = 0
    /// The color as it will be used; always opaque.
    private(set) var color: PixelColor

    init(color: PixelColor) {
        self.color = PixelColor(r: color.r, g: color.g, b: color.b)
        setHSBFromColor()
    }

    // MARK: - Editing

    /// A point in the color field (both 0...1; y = 0 is the top).
    mutating func pick(fieldX x: Double, y: Double) {
        hue = min(max(x, 0), 0.999_999)
        saturation = 1 - min(max(y, 0), 1)
        updateColorFromHSB()
    }

    mutating func setBrightness(_ value: Double) {
        brightness = min(max(value, 0), 1)
        updateColorFromHSB()
    }

    mutating func setRed(_ value: Int) { setRGB(r: value, g: Int(color.g), b: Int(color.b)) }
    mutating func setGreen(_ value: Int) { setRGB(r: Int(color.r), g: value, b: Int(color.b)) }
    mutating func setBlue(_ value: Int) { setRGB(r: Int(color.r), g: Int(color.g), b: value) }

    /// "#RRGGBB" (the # is optional, any letter case). Other text is ignored.
    mutating func setHex(_ text: String) {
        var digits = text.trimmingCharacters(in: .whitespaces)
        if digits.hasPrefix("#") { digits.removeFirst() }
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return }
        setRGB(r: Int(value >> 16 & 0xFF), g: Int(value >> 8 & 0xFF), b: Int(value & 0xFF))
    }

    /// The color as "#RRGGBB".
    var hex: String {
        String(format: "#%02X%02X%02X", color.r, color.g, color.b)
    }

    // MARK: - Conversions

    private mutating func setRGB(r: Int, g: Int, b: Int) {
        func clamp(_ value: Int) -> UInt8 { UInt8(min(max(value, 0), 255)) }
        color = PixelColor(r: clamp(r), g: clamp(g), b: clamp(b))
        setHSBFromColor()
    }

    /// Keeps the hue (and saturation) of black and greys, where RGB says
    /// nothing about them, so the field marker does not jump.
    private mutating func setHSBFromColor() {
        let r = Double(color.r) / 255, g = Double(color.g) / 255, b = Double(color.b) / 255
        let maxValue = max(r, g, b), minValue = min(r, g, b), delta = maxValue - minValue
        brightness = maxValue
        guard maxValue > 0 else { return }
        saturation = delta / maxValue
        guard delta > 0 else { return }
        var h: Double
        if maxValue == r {
            h = (g - b) / delta
        } else if maxValue == g {
            h = (b - r) / delta + 2
        } else {
            h = (r - g) / delta + 4
        }
        h /= 6
        hue = h < 0 ? h + 1 : h
    }

    private mutating func updateColorFromHSB() {
        let sector = hue * 6
        let index = Int(sector) % 6
        let fraction = sector - Double(Int(sector))
        let v = brightness, s = saturation
        let p = v * (1 - s), q = v * (1 - s * fraction), t = v * (1 - s * (1 - fraction))
        let (r, g, b): (Double, Double, Double) = switch index {
        case 0: (v, t, p)
        case 1: (q, v, p)
        case 2: (p, v, t)
        case 3: (p, q, v)
        case 4: (t, p, v)
        default: (v, p, q)
        }
        color = PixelColor(r: UInt8((r * 255).rounded()), g: UInt8((g * 255).rounded()), b: UInt8((b * 255).rounded()))
    }
}
