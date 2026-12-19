//
//  P3App.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
import SwiftData

@main
struct DisplayP3PreviewApp: App {
    @AppStorage("accent_r") private var r: Double = 1.0
    @AppStorage("accent_g") private var g: Double = 0.8
    @AppStorage("accent_b") private var b: Double = 0.0
    @AppStorage("max_EDR") private var EDR: Double = 2.0

    var body: some Scene {
        WindowGroup {
            ContentView(r: $r, g: $g, b: $b, EDR: $EDR)
        }
        .modelContainer(for: SavedColor.self)
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
