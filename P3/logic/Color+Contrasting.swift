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

    @AppStorage(SettingsKey.contrastingAnimDuration) private var animDuration: Double = SettingsDefaults.contrastingAnimDuration

    private var opacity: Double {
        contrastingColor == .black ? 0.75 : 1.0
    }

    func body(content: Content) -> some View {
        content
            .foregroundStyle(contrastingColor)
            .opacity(opacity)
            .animation(.easeInOut(duration: animDuration), value: contrastingColor)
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
        let resolved = self.resolve(in: EnvironmentValues())
        let luminance = (0.299 * Double(resolved.red)) +
                        (0.587 * Double(resolved.green)) +
                        (0.114 * Double(resolved.blue))
        return luminance > 0.5 ? .black : .white
    }
}
