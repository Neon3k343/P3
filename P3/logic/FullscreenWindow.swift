//
//  FullscreenWindow.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

#if os(macOS)

import SwiftUI
import AppKit

// MARK: - FullscreenWindow

final class FullscreenWindow: NSWindow {
    var onExit: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    // Esc key (more reliable than .onExitCommand in a borderless window)
    override func cancelOperation(_ sender: Any?) {
        onExit?()
    }
}

// MARK: - FullscreenController

@MainActor
final class FullscreenController {
    static let shared = FullscreenController()
    
    private var window: FullscreenWindow?

    func enter<Content: View>(
        onExit: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        guard window == nil,
              let screen = NSApp.keyWindow?.screen ?? NSScreen.main else { return }

        let w = FullscreenWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        
        w.level = .screenSaver
        w.isOpaque = true
        w.hasShadow = false
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        w.onExit = onExit
        w.contentView = NSHostingView(
            rootView: content()
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { onExit() }
        )
        
        w.setFrame(screen.frame, display: true)
        NSApp.presentationOptions = [.hideMenuBar, .hideDock]
        w.makeKeyAndOrderFront(nil)
        window = w
    }

    func exit() {
        guard let w = window else { return }
        
        NSApp.presentationOptions = []
        w.orderOut(nil)
        window = nil
    }
}

#endif
