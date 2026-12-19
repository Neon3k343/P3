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