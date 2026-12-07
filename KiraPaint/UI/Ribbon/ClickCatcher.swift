//
//  ClickCatcher.swift
//  KiraPaint
//
//  SwiftUI cannot detect right clicks, so this tiny AppKit view reports them.
//  Left click is `.primary`; right click and Ctrl+click are `.secondary`
//  (architecture invariant 5).
//

import AppKit
import SwiftUI

enum ClickKind {
    case primary
    case secondary
}

/// A transparent overlay that reports clicks. Use it with `.overlay`.
struct ClickCatcher: NSViewRepresentable {
    let onClick: (ClickKind) -> Void

    func makeNSView(context: Context) -> CatcherView {
        let view = CatcherView()
        view.onClick = onClick
        return view
    }

    func updateNSView(_ nsView: CatcherView, context: Context) {
        nsView.onClick = onClick
    }

    final class CatcherView: NSView {
        var onClick: ((ClickKind) -> Void)?

        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            onClick?(event.modifierFlags.contains(.control) ? .secondary : .primary)
        }

        override func rightMouseDown(with event: NSEvent) {
            onClick?(.secondary)
        }
    }
}
