//
//  WindowCloseGuard.swift
//  KiraPaint
//
//  Lets the canvas ask "Save the changes?" before its window closes or the
//  app quits. SwiftUI has no way to stop a window from closing, so this
//  takes the window's delegate place, answers only `windowShouldClose`, and
//  passes every other delegate message on to SwiftUI's own delegate.
//

import AppKit

final class WindowCloseGuard: NSObject, NSWindowDelegate {
    /// Every guard alive, for the app's quit question.
    private static let all = NSHashTable<WindowCloseGuard>.weakObjects()

    private(set) weak var window: NSWindow?
    private weak var original: NSWindowDelegate?
    /// Set after the user agreed, so the next close goes through.
    private var isConfirmed = false

    /// `true` when closing would lose changes.
    var hasUnsavedChanges: () -> Bool = { false }
    /// Asks the user; calls the first closure to go on, the second to stop.
    var confirm: (_ proceed: @escaping () -> Void, _ cancelled: @escaping () -> Void) -> Void = { proceed, _ in proceed() }

    init(window: NSWindow) {
        self.window = window
        original = window.delegate
        super.init()
        window.delegate = self
        Self.all.add(self)
    }

    /// A guard whose window has unsaved changes, for the quit question.
    static var withUnsavedChanges: WindowCloseGuard? {
        all.allObjects.first { $0.window != nil && $0.hasUnsavedChanges() }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard isConfirmed || !hasUnsavedChanges() else {
            confirm({ [weak self] in
                self?.isConfirmed = true
                sender.performClose(nil)
            }, {})
            return false
        }
        return original?.windowShouldClose?(sender) ?? true
    }

    // Everything else goes to SwiftUI's delegate.

    override func responds(to selector: Selector!) -> Bool {
        super.responds(to: selector) || (original?.responds(to: selector) ?? false)
    }

    override func forwardingTarget(for selector: Selector!) -> Any? {
        original?.responds(to: selector) == true ? original : nil
    }
}

/// Asks before quitting when the picture has unsaved changes.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let closeGuard = WindowCloseGuard.withUnsavedChanges else { return .terminateNow }
        closeGuard.confirm(
            { sender.reply(toApplicationShouldTerminate: true) },
            { sender.reply(toApplicationShouldTerminate: false) }
        )
        return .terminateLater
    }
}
