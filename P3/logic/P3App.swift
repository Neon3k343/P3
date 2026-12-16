//
//  File.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import Foundation
import SwiftUI

@main struct DisplayP3PreviewApp: App {
    
    @AppStorage("accent_r") private var r: Double = 1.0
    @AppStorage("accent_g") private var g: Double = 0.8
    @AppStorage("accent_b") private var b: Double = 0.0
            
    private var P3Color: Color {
        Color(.displayP3, red: r, green: g, blue: b)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(r: $r, g: $g, b: $b)
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
