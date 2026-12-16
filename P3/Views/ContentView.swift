//
//  ContentView.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI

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

struct ContentView: View {
    
    @FocusState private var isInputFocused: Bool
    @State private var isFullScreen: Bool = false
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    
    var body: some View {
        if !isInputFocused {
            TabView{
                Tab("P3", systemImage: "paintpalette"){
                    P3View(isInputFocused: $isInputFocused, isFullScreen: $isFullScreen, r: $r, g: $g, b: $b)
                        .hidesTabBar(isFullScreen)
                }
                Tab("Saved Colors", systemImage: "list.bullet"){
                    SavedColorsView()
                        .hidesTabBar(isFullScreen)
                }
            }
            .animation(.easeInOut, value: isFullScreen)
        }
        
    }
}

#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0))
}
