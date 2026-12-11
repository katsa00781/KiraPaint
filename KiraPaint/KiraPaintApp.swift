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
