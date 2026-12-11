//
//  SavePanel.swift
//  KiraPaint
//
//  The AppKit open and save panels, the "save changes?" question and the
//  alerts. Files are only reachable through user-chosen panels (see
//  architecture: Auth and Access Model).
//

import AppKit
import UniformTypeIdentifiers

/// The answer to "Do you want to save the changes?".
enum UnsavedChangesChoice {
    case save
    case dontSave
    case cancel
}

enum SavePanel {

    /// Shows a "Save" sheet with a format menu (PNG, JPEG, BMP; `format`
    /// first chosen). Calls `completion` with the chosen URL and format, or
    /// not at all if the user cancels.
    static func askForSaveLocation(
        in window: NSWindow?,
        suggestedName: String,
        format: ImageFormat,
        completion: @escaping (URL, ImageFormat) -> Void
    ) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = ImageFormat.allCases.map(\.contentType)
        panel.showsContentTypes = true
        panel.currentContentType = format.contentType
        panel.nameFieldStringValue = suggestedName
        panel.canCreateDirectories = true
        present(panel, in: window) {
            guard let url = panel.url else { return }
            completion(url, ImageFormat(url: url) ?? format)
        }
    }

    /// Shows an "Open" sheet for one PNG, JPEG or BMP picture.
    static func askForPictureToOpen(in window: NSWindow?, completion: @escaping (URL) -> Void) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = ImageFormat.allCases.map(\.contentType)
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        present(panel, in: window) {
            if let url = panel.url { completion(url) }
        }
    }

    /// Paint's question before New, Open or closing: Save, Don't Save, Cancel.
    static func askToSaveChanges(
        in window: NSWindow?,
        pictureName: String,
        completion: @escaping (UnsavedChangesChoice) -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = "Do you want to save the changes to \(pictureName)?"
        alert.informativeText = "If you don't save, your changes will be lost."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Don't Save")
        alert.addButton(withTitle: "Cancel")
        let handle: (NSApplication.ModalResponse) -> Void = { response in
            switch response {
            case .alertFirstButtonReturn: completion(.save)
            case .alertSecondButtonReturn: completion(.dontSave)
            default: completion(.cancel)
            }
        }
        if let window {
            alert.beginSheetModal(for: window, completionHandler: handle)
        } else {
            handle(alert.runModal())
        }
    }

    /// A short message, e.g. that an opened picture was made smaller.
    static func inform(_ message: String, in window: NSWindow?) {
        let alert = NSAlert()
        alert.messageText = message
        if let window {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }

    /// Runs `panel` as a sheet (or a window) and calls `chosen` after OK.
    private static func present(_ panel: NSSavePanel, in window: NSWindow?, chosen: @escaping () -> Void) {
        let handle: (NSApplication.ModalResponse) -> Void = { response in
            if response == .OK { chosen() }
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
