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
    #if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    @AppStorage(SettingsKey.accentR) private var r: Double = SettingsDefaults.accentR
    @AppStorage(SettingsKey.accentG) private var g: Double = SettingsDefaults.accentG
    @AppStorage(SettingsKey.accentB) private var b: Double = SettingsDefaults.accentB
    @AppStorage(SettingsKey.maxEDR) private var EDR: Double = SettingsDefaults.maxEDR
    @AppStorage(SettingsKey.edrInfoShown) private var hasShownEDRInfo: Bool = SettingsDefaults.edrInfoShown
    @State private var isEDR: Bool = false
    @State private var isFullScreen: Bool = false
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif

    var body: some Scene {
        WindowGroup(id: "main") {
            @State var isMenuBarExtra: Bool = false
            ContentView(isFullScreen: $isFullScreen, r: $r, g: $g, b: $b, EDR: $EDR, isMenuBarExtra: $isMenuBarExtra)
            #if os(macOS)
            .frame(minWidth: 320, minHeight: 320)
            .background(
                WindowButtonHider(hidesButtons: isFullScreen)
            )
            .onAppear {
                appDelegate.onOpenMainWindow = {
                    openWindow(id: "main")
                }
            }
            #endif
        }
        .modelContainer(for: SavedColor.self)
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        #endif
        #if os(macOS)
        MenuBarExtra("P3", systemImage: "eyedropper.halffull"){
            @State var isMenuBarExtra: Bool = true
            ContentView(isFullScreen: $isFullScreen, r: $r, g: $g, b: $b, EDR: $EDR, isMenuBarExtra: $isMenuBarExtra)
                .frame(width: 320, height: 320)
        }
        .modelContainer(for: SavedColor.self)
        .menuBarExtraStyle(.window)
        #endif
        
        
        
    }
    
}

#if os(macOS)
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var eventMonitor: Any?
    var onOpenMainWindow: (() -> Void)?

    func applicationDidFinishLaunching(_ notification: Notification) {
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown]) { [weak self] event in
            guard let self,
                  let window = event.window,
                  window.className.contains("NSStatusBarWindow") else {
                return event
            }

            let menu = NSMenu()
            let openItem = NSMenuItem(title: "Open P3", action: #selector(self.openMainWindow), keyEquivalent: "")
            openItem.target = self
            menu.addItem(openItem)

            let quitItem = NSMenuItem(title: "Quit P3", action: #selector(self.quitApp), keyEquivalent: "q")
            quitItem.target = self
            menu.addItem(quitItem)

            let location = window.contentView?.convert(event.locationInWindow, from: nil) ?? event.locationInWindow
            menu.popUp(positioning: nil, at: location, in: window.contentView)
            return nil
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
    }

    @objc private func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        onOpenMainWindow?()
        if let window = NSApp.windows.first(where: {
            $0.canBecomeMain && !$0.className.contains("NSStatusBar") && !$0.className.contains("MenuBarExtra")
        }) {
            window.makeKeyAndOrderFront(nil)
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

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
