//
//  SavePanel.swift
//  KiraPaint
//
//  The AppKit save panel and error alert. Files are only reachable through
//  user-chosen panels (see architecture: Auth and Access Model).
//

import AppKit
import UniformTypeIdentifiers

enum SavePanel {

    /// Shows a "Save" sheet on `window` for a PNG file. Calls `completion`
    /// with the chosen URL, or not at all if the user cancels.
    static func askForPNGLocation(
        in window: NSWindow?,
        suggestedName: String,
        completion: @escaping (URL) -> Void
    ) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = suggestedName
        panel.canCreateDirectories = true

        let handle: (NSApplication.ModalResponse) -> Void = { response in
            guard response == .OK, let url = panel.url else { return }
            completion(url)
        }
        if let window {
            panel.beginSheetModal(for: window, completionHandler: handle)
        } else {
            panel.begin(completionHandler: handle)
        }
    }

    /// Shows `error` to the user as an alert sheet.
    static func show(_ error: Error, in window: NSWindow?) {
        let alert = NSAlert(error: error)
        if let window {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }
}
