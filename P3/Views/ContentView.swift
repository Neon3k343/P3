//
//  ContentView.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
import SwiftData

#if os(macOS)
import AppKit
#else
import UIKit
#endif

// MARK: - View Extensions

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

// MARK: - ContentView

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
            .sheet(isPresented: $isSavedColorsViewPresent) {
                SavedColorsView(r: $r, g: $g, b: $b)
                    .presentationDragIndicator(.visible)
                    .presentationDetents([.fraction(0.45), .fraction(0.25)], selection: $sheetDetent)
            }
        #if os(iOS)
            .statusBarHidden(true)
            .toolbar {
                if #available(iOS 27.0, *) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Saved Colors", systemImage: "paintpalette") {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isSavedColorsViewPresent.toggle()
                            }
                        }
                        .visibilityPriority(.high)
                    }
                }
            }
        #endif
    }
}

#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0))
        .modelContainer(for: SavedColor.self, inMemory: true)
}
