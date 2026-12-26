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
    @Binding var isFullScreen: Bool
    @FocusState private var focusedField: ColorField?
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    @Binding var EDR: Double
    @Binding var isMenuBarExtra: Bool
    
    var body: some View {
        P3View(focusedField: $focusedField, isFullScreen: $isFullScreen, r: $r, g: $g, b: $b, EDR: $EDR, isMenuBarExtra: $isMenuBarExtra)
            .hidesTabBar(isFullScreen)
            #if os(iOS)
            .statusBarHidden(true)
            #endif
            
    }
}
