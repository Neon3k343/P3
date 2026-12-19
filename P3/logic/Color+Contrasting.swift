//
//  Color+Contrasting.swift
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

// MARK: - ContrastingStyle

/// Applies a foreground color and reduced opacity based on the given
/// contrasting color, with a smooth animated transition.
struct ContrastingStyle: ViewModifier {
    let contrastingColor: Color

    private var opacity: Double {
        contrastingColor == .black ? 0.5 : 1.0
    }

    func body(content: Content) -> some View {
        content
            .foregroundStyle(contrastingColor)
            .opacity(opacity)
            .animation(.easeInOut(duration: 0.25), value: contrastingColor)
    }
}

extension View {
    /// Applies contrasting foreground color and opacity with an animated transition
    func contrastingStyle(_ contrastingColor: Color) -> some View {
        modifier(ContrastingStyle(contrastingColor: contrastingColor))
    }
}

// MARK: - Color Extension

extension Color {
    /// Returns black or white based on the color's luminance for optimal contrast
    func contrasting() -> Color {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        #if canImport(UIKit)
        // Convert SwiftUI Color to UIColor to extract RGB components
        guard UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return .white
        }
        #else
        guard let converted = NSColor(self).usingColorSpace(.sRGB) else {
            return .white
        }
        converted.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #endif
        
        // Standard relative luminance formula
        let luminance = (0.299 * red) + (0.587 * green) + (0.114 * blue)
        
        return luminance > 0.5 ? .black : .white
    }
}