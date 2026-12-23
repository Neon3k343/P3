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
    @AppStorage(SettingsKey.edrInfoShown) private var hasShownEDRInfo: Bool = SettingsDefaults.edrInfoShown
    @State private var isEDR: Bool = false
    @State private var isFullScreen: Bool = false

    var body: some Scene {
        WindowGroup {
            ContentView(isFullScreen: $isFullScreen, r: $r, g: $g, b: $b, EDR: $EDR)
            #if os(macOS)
            .frame(minWidth: 240, minHeight: 200)
            .background(
                WindowButtonHider(hidesButtons: isFullScreen)
            )
            #endif
        }
        .modelContainer(for: SavedColor.self)
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        #endif
        #if os(macOS)
        MenuBarExtra("P3", systemImage: "eyedropper.halffull"){
            SavedColorsView(r: $r, g: $g, b: $b, EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo)
                .frame(width: 320, height: 400)
        }
        .modelContainer(for: SavedColor.self)
        .menuBarExtraStyle(.window)
        #endif
    }
    
}

#if os(macOS)
import AppKit

/// Hides the window's traffic-light buttons while in full-screen (immersive) mode.
/// Re-applies the configuration on every update so toggles take effect immediately.
struct WindowButtonHider: NSViewRepresentable {
    var hidesButtons: Bool

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        // The window isn't attached yet at this point, so defer until the next runloop tick.
        DispatchQueue.main.async { [weak view] in
            guard let view else { return }
            applyHiding(view)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { [weak nsView] in
            guard let nsView else { return }
            applyHiding(nsView)
        }
    }

    private func applyHiding(_ view: NSView) {
        guard let window = view.window else { return }
        window.standardWindowButton(.closeButton)?.isHidden = hidesButtons
        window.standardWindowButton(.miniaturizeButton)?.isHidden = hidesButtons
        window.standardWindowButton(.zoomButton)?.isHidden = hidesButtons
    }
}
#endif
