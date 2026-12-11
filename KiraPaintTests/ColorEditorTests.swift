//
//  ColorEditorTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ColorEditorTests {

    private let red = PixelColor(r: 255, g: 0, b: 0)

    @Test func startsWithTheGivenColor() {
        let editor = ColorEditor(color: PixelColor(r: 0, g: 162, b: 232))
        #expect(editor.color == PixelColor(r: 0, g: 162, b: 232))
        #expect(editor.hex == "#00A2E8")
    }

    @Test func fieldAndSliderMakeTheColor() {
        var editor = ColorEditor(color: .black)
        editor.setBrightness(1)
        editor.pick(fieldX: 0, y: 0)                 // left top: pure red
        #expect(editor.color == red)
        editor.pick(fieldX: 1.0 / 3, y: 0)           // a third across: green
        #expect(editor.color == PixelColor(r: 0, g: 255, b: 0))
        editor.pick(fieldX: 0.5, y: 1)               // bottom: no saturation, white
        #expect(editor.color == .white)
        editor.setBrightness(0)
        #expect(editor.color == .black)
    }

    @Test func rgbAndHexFieldsFollowEachOther() {
        var editor = ColorEditor(color: .black)
        editor.setRed(255)
        editor.setGreen(127)
        editor.setBlue(39)
        #expect(editor.hex == "#FF7F27")
        editor.setHex("3f48cc")
        #expect(editor.color == PixelColor(r: 63, g: 72, b: 204))
        editor.setHex("#12")                         // ignored
        #expect(editor.hex == "#3F48CC")
        editor.setRed(400)
        #expect(editor.color.r == 255)
    }

    @Test func hsbRoundTripKeepsTheColor() {
        for color in [red, PixelColor(r: 34, g: 177, b: 76), PixelColor(r: 163, g: 73, b: 164), PixelColor(r: 127, g: 127, b: 127)] {
            var editor = ColorEditor(color: color)
            editor.setBrightness(editor.brightness)   // rebuilds the color from HSB
            #expect(editor.color == color)
        }
    }

    @Test func greysKeepTheHue() {
        var editor = ColorEditor(color: red)
        editor.setBrightness(0)
        #expect(editor.hue == 0 && editor.saturation == 1)
        editor.setBrightness(1)
        #expect(editor.color == red)
    }
}

struct CustomColorsTests {

    private func color(_ value: UInt8) -> PixelColor { PixelColor(r: value, g: 0, b: 0) }

    @Test func fillsEmptySlotsFromTheLeft() {
        var custom = CustomColors()
        #expect(custom.slots.count == 10 && custom.slots.allSatisfy { $0 == nil })
        custom.add(color(1))
        custom.add(color(2))
        #expect(custom.slots[0] == color(1) && custom.slots[1] == color(2) && custom.slots[2] == nil)
    }

    @Test func fullRowDropsTheOldest() {
        var custom = CustomColors()
        for value in 1...11 { custom.add(color(UInt8(value))) }
        #expect(custom.slots.first == color(2))
        #expect(custom.slots.last == color(11))
    }

    @Test func sameColorIsNotAddedTwice() {
        var custom = CustomColors()
        custom.add(color(5))
        custom.add(color(5))
        #expect(custom.slots.compactMap { $0 } == [color(5)])
    }
}
