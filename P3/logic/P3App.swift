//
//  P3App.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
import SwiftData

@main
struct P3App: App {
    @AppStorage(SettingsKey.accentR) private var r: Double = SettingsDefaults.accentR
    @AppStorage(SettingsKey.accentG) private var g: Double = SettingsDefaults.accentG
    @AppStorage(SettingsKey.accentB) private var b: Double = SettingsDefaults.accentB
    @AppStorage(SettingsKey.maxEDR) private var EDR: Double = SettingsDefaults.maxEDR

    init() {
        AppLogger.shared.log("P3 launched — version \(Feedback.appVersion)")
    }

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
