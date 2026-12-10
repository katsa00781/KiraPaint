//
//  ZoomTests.swift
//  KiraPaintTests
//

import Testing
@testable import KiraPaint

struct ZoomTests {

    @Test func stepsGoThroughTheLevels() {
        #expect(Zoom.zoomedIn(from: 1) == 2)
        #expect(Zoom.zoomedOut(from: 1) == 0.5)
        #expect(Zoom.zoomedIn(from: 8) == 8)
        #expect(Zoom.zoomedOut(from: 0.125) == 0.125)
    }

    @Test func stepsFromAPinchValueSnapToTheNextLevel() {
        #expect(Zoom.zoomedIn(from: 1.4) == 2)
        #expect(Zoom.zoomedOut(from: 1.4) == 1)
    }

    @Test func sliderShowsTheNearestLevel() {
        #expect(Zoom.nearestLevelIndex(to: 1) == 3)
        #expect(Zoom.nearestLevelIndex(to: 1.4) == 3)
        #expect(Zoom.nearestLevelIndex(to: 7.9) == Zoom.levels.count - 1)
        #expect(Zoom.nearestLevelIndex(to: 0.1) == 0)
    }

    @Test func pinchIsClamped() {
        #expect(Zoom.clamped(20) == 8)
        #expect(Zoom.clamped(0.01) == 0.125)
        #expect(Zoom.clamped(1.5) == 1.5)
    }

    @Test func percentTextLooksLikePaint() {
        #expect(Zoom.percentText(1) == "100%")
        #expect(Zoom.percentText(0.125) == "12.5%")
        #expect(Zoom.percentText(4) == "400%")
    }

    @Test func viewSettingsStartLikePaint() {
        let state = DocumentState()
        #expect(state.zoom == 1)
        #expect(!state.showsRulers && !state.showsGridlines && state.showsStatusBar)
    }
}

struct RulerTests {

    @Test func numbersAreAtLeast50PointsApart() {
        #expect(Ruler.labelStep(zoom: 1) == 50)
        #expect(Ruler.labelStep(zoom: 8) == 10)
        #expect(Ruler.labelStep(zoom: 0.125) == 500)
        #expect(Ruler.labelStep(zoom: 2) == 50)
    }
}
