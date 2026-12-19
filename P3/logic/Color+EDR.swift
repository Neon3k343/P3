//
//  Color+EDR.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

extension Color {
    /// Display P3 color built in the *extended* Display P3 color space.
    ///
    /// Components in `0...1` render identically to standard Display P3.
    /// Values above `1.0` render as EDR (brighter than SDR white) on
    /// EDR-capable displays (XDR / HDR displays on iPhone, iPad, Mac,
    /// and Vision Pro); elsewhere they are clamped to the display range.
    init(edrDisplayP3 red: Double, green: Double, blue: Double) {
        let components: [CGFloat] = [red, green, blue, 1.0]
        let space = CGColorSpace(name: CGColorSpace.extendedDisplayP3)

        #if canImport(UIKit)
        if let space,
           let cgColor = CGColor(colorSpace: space, components: components) {
            self = Color(uiColor: UIColor(cgColor: cgColor))
            return
        }
        #else
        if let space,
           let nsColorSpace = NSColorSpace(cgColorSpace: space) {
            self = Color(nsColor: NSColor(colorSpace: nsColorSpace,
                                          components: components,
                                          count: components.count))
            return
        }
        #endif

        // Fallback: standard Display P3 with clamped components
        self = Color(.displayP3,
                     red: min(max(red, 0.0), 1.0),
                     green: min(max(green, 0.0), 1.0),
                     blue: min(max(blue, 0.0), 1.0),
                     opacity: 1.0)
    }
}