//
//  ResizeSettingsTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ResizeSettingsTests {

    @Test func startsUnchangedAt100Percent() {
        let settings = ResizeSettings(width: 800, height: 600)
        #expect(settings.byPercentage)
        #expect(settings.horizontal == 100 && settings.vertical == 100)
        #expect(settings.maintainsAspectRatio)
        #expect(settings.isUnchanged)
    }

    @Test func percentKeepsTheRatio() {
        var settings = ResizeSettings(width: 800, height: 600)
        settings.setHorizontal(50)
        #expect(settings.vertical == 50)
        #expect(settings.targetSize == (400, 300))
        #expect(!settings.isUnchanged)
    }

    @Test func pixelsKeepTheRatio() {
        var settings = ResizeSettings(width: 800, height: 600)
        settings.setByPercentage(false)
        #expect(settings.horizontal == 800 && settings.vertical == 600)
        settings.setVertical(300)
        #expect(settings.horizontal == 400)
        settings.setByPercentage(true)
        #expect(settings.horizontal == 50 && settings.vertical == 50)
    }

    @Test func withoutTheRatioSidesAreFree() {
        var settings = ResizeSettings(width: 800, height: 600)
        settings.maintainsAspectRatio = false
        settings.setHorizontal(200)
        #expect(settings.vertical == 100)
        #expect(settings.targetSize == (1600, 600))
    }

    @Test func sizesAndAnglesStayInTheirLimits() {
        var settings = ResizeSettings(width: 3000, height: 10)
        settings.setHorizontal(1000)
        #expect(settings.targetSize == (Bitmap.maxDimension, 100))
        settings.setHorizontal(0)
        #expect(settings.horizontal == 1)
        #expect(settings.targetSize.width >= 1)
        settings.setSkewHorizontal(120)
        settings.setSkewVertical(-120)
        #expect(settings.skewHorizontal == 89 && settings.skewVertical == -89)
    }
}
