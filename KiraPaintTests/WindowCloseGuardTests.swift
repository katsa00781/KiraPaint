//
//  WindowCloseGuardTests.swift
//  KiraPaintTests
//

import AppKit
import Testing
@testable import KiraPaint

@MainActor
struct WindowCloseGuardTests {

    /// A delegate standing in for SwiftUI's own one.
    private final class OriginalDelegate: NSObject, NSWindowDelegate {
        var resized = false
        func windowDidResize(_ notification: Notification) { resized = true }
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 50, height: 50), styleMask: [.titled, .closable], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        return window
    }

    @Test func savedPictureClosesWithoutAsking() {
        let window = makeWindow()
        let closeGuard = WindowCloseGuard(window: window)
        var asked = false
        closeGuard.confirm = { _, _ in asked = true }
        #expect(closeGuard.windowShouldClose(window))
        #expect(!asked)
    }

    @Test func unsavedPictureAsksAndCancelKeepsTheWindow() {
        let window = makeWindow()
        let closeGuard = WindowCloseGuard(window: window)
        closeGuard.hasUnsavedChanges = { true }
        var asked = 0
        closeGuard.confirm = { _, cancelled in
            asked += 1
            cancelled()
        }
        #expect(!closeGuard.windowShouldClose(window))
        #expect(asked == 1)
        #expect(WindowCloseGuard.withUnsavedChanges === closeGuard)
    }

    @Test func otherDelegateMessagesReachTheOriginalDelegate() {
        let window = makeWindow()
        let original = OriginalDelegate()
        window.delegate = original
        let closeGuard = WindowCloseGuard(window: window)
        #expect(window.delegate === closeGuard)
        #expect(closeGuard.responds(to: #selector(NSWindowDelegate.windowDidResize(_:))))
        window.delegate?.windowDidResize?(Notification(name: NSWindow.didResizeNotification, object: window))
        #expect(original.resized)
    }
}
