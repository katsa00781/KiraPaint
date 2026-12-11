//
//  KiraPaintApp.swift
//  KiraPaint
//
//  Created by Kácsor Zsolt on 2026. 12. 04..
//

import SwiftUI

@main
struct KiraPaintApp: App {
    @State private var document = DocumentState()
    /// Asks before quitting with unsaved changes.
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(document)
        }
        .commands {
            FileCommands()
            EditCommands()
            ViewCommands(document: document)
        }
    }
}
