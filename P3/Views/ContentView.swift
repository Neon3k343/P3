//
//  ContentView.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif
import SwiftData

extension View {
    @ViewBuilder
    func hidesTabBar(_ hidden: Bool) -> some View {
        #if os(iOS)
        self.toolbar(hidden ? .hidden : .visible, for: .tabBar)
        #else
        self
        #endif
    }
}

extension Color {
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


struct ContentView: View {
    
    @State private var isFullScreen: Bool = false
    @State var sheetDetent: PresentationDetent = .fraction(0.25)
    @State var isSavedColorsViewPresent: Bool = false
    @FocusState private var focusedField: ColorField?
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    
    var body: some View {
        P3View(focusedField: $focusedField, isFullScreen: $isFullScreen, r: $r, g: $g, b: $b)
            .hidesTabBar(isFullScreen)
            .sheet(isPresented: $isSavedColorsViewPresent){
                SavedColorsView(r: $r, g: $g, b: $b)
                    .presentationDragIndicator(.visible)
                    .presentationDetents([.fraction(0.45), .fraction(0.25)], selection: $sheetDetent)
            }
#if os(iOS)
            .statusBarHidden(true)
            .toolbar {
                
                if #available(iOS 27.0, *) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Saved Colors", systemImage: "paintpalette"){
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isSavedColorsViewPresent.toggle()
                            }
                        }
                    }
                    .visibilityPriority(.high)
                }
            }
#endif
    }
}

#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0))
        .modelContainer(for: SavedColor.self, inMemory: true)
}
