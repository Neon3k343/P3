//
//  P3View.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
import SwiftData

// MARK: - ColorField

/// Identifies which color field currently has focus
enum ColorField: Hashable {
    case red, green, blue
}

// MARK: - SliderDetent

enum SliderDetent {
    case none
    case pointOne
    case pointZeroFive

    var step: Double? {
        switch self {
        case .none: return nil
        case .pointOne: return 0.100
        case .pointZeroFive: return 0.050
        }
    }

    var label: String {
        guard let step else {
            // Localizable "Off" string
            return String(localized: "Off")
        }
        
        // Formats according to the device's locale:
        // US/UK -> "0.1", "0.05"
        // Most of Europe (DE, FR, PL, etc.) -> "0,1", "0,05"
        return step.formatted(
            .number
                .locale(.autoupdatingCurrent)
                .precision(.fractionLength(1...3))
        )
    }

    var next: SliderDetent {
        switch self {
        case .none: return .pointOne
        case .pointOne: return .pointZeroFive
        case .pointZeroFive: return .none
        }
    }
}

// MARK: - SavedColorsPresentation

/// Presents the saved colors list.
/// - macOS: narrow windows (below `compactWidthThreshold`) push a `navigationDestination`; wider windows get an inspector.
/// - iPadOS: uses `.inspector`, which adapts between a sheet and a trailing column.
/// - iPhone: always gets a sheet.
private struct SavedColorsPresentation: ViewModifier {
    /// Below this window width, the compact presentation (`navigationDestination` on macOS) is used instead of the inspector.
    private static let compactWidthThreshold: CGFloat = 580

    @Binding var showList: Bool
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    @Binding var EDR: Double
    @Binding var isEDR: Bool
    @Binding var hasShownEDRInfo: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            // iPad: .inspector automatically adapts between a sheet in compact widths
            // and a trailing inspector column in regular widths.
            content
                .inspector(isPresented: $showList) {
                    SavedColorsView(r: $r, g: $g, b: $b, EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, showList: $showList)
                        .inspectorColumnWidth(min: 280, ideal: 320, max: 400)
                }
        } else {
            // iPhone: always present the list in a sheet.
            content
                .sheet(isPresented: $showList) {
                    SavedColorsView(r: $r, g: $g, b: $b, EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, showList: $showList)
                        .presentationDetents([.medium, .large])
                }
        }
        #elseif os(macOS)
        GeometryReader { proxy in
            if proxy.size.width < Self.compactWidthThreshold {
                // Narrow: push the saved colors list via navigationDestination.
                // Wrapped in NavigationStack because P3View has no outer stack.
                NavigationStack {
                    content
                        .navigationDestination(isPresented: $showList) {
                            SavedColorsView(r: $r, g: $g, b: $b, EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, showList: $showList)
                        }
                }
            } else {
                // Wide: present the list in an inspector.
                content
                    .inspector(isPresented: $showList) {
                        SavedColorsView(r: $r, g: $g, b: $b, EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, showList: $showList)
                            .inspectorColumnWidth(min: 280, ideal: 320, max: 400)
                    }
            }
        }
        #endif
    }
}

// MARK: - P3View

struct P3View: View {
    #if os(iOS)
    @State private var orientation = UIDevice.current.orientation
    #endif
    
    @FocusState.Binding var focusedField: ColorField?
    @Binding var isFullScreen: Bool
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    @Binding var EDR: Double
    @Binding var isMenuBarExtra: Bool
    
    @State private var sliderDetent: SliderDetent = .none
    @State private var showList: Bool = false
    @State private var isColorSaved: Bool = false
    @State private var isEDR: Bool = false
    @State private var showEDRInfo: Bool = false
    @AppStorage(SettingsKey.edrInfoShown) private var hasShownEDRInfo: Bool = SettingsDefaults.edrInfoShown
    @AppStorage(SettingsKey.fullscreenAnimDuration) private var fullscreenAnimDuration: Double = SettingsDefaults.fullscreenAnimDuration
    @AppStorage(SettingsKey.edrAnimDuration) private var edrAnimDuration: Double = SettingsDefaults.edrAnimDuration

    private var p3Color: Color {
        Color(edrDisplayP3: r, green: g, blue: b)
    }
    
    private var contrastingColor: Color {
        p3Color.contrasting()
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            p3Color
                .ignoresSafeArea()
                .onTapGesture {
                    if focusedField != nil {
                        focusedField = nil
                    } else {
                        withAnimation(.easeInOut(duration: fullscreenAnimDuration)) {
                            isFullScreen.toggle()
                        }
                    }
                }
            
            if !isFullScreen {
                VStack(spacing: 16) {
                    
                    TopControlBar(
                        isEDR: $isEDR,
                        hasShownEDRInfo: $hasShownEDRInfo,
                        showEDRInfo: $showEDRInfo,
                        contrastingColor: contrastingColor
                    )
                    #if os(iOS)
                    .padding(.horizontal, 24)
                    .safeAreaPadding(orientation.isLandscape ? .top : .horizontal)
                    #endif
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    
                    Spacer()
                    
                    ColorControlBar(
                        r: $r,
                        g: $g,
                        b: $b,
                        EDR: $EDR,
                        showList: $showList,
                        sliderDetent: $sliderDetent,
                        isColorSaved: $isColorSaved,
                        isEDR: $isEDR,
                        hasShownEDRInfo: $hasShownEDRInfo,
                        showEDRInfo: $showEDRInfo,
                        fullscreenAnimDuration: $fullscreenAnimDuration,
                        edrAnimDuration: $edrAnimDuration,
                        contrastingColor: contrastingColor
                    )
                    
                    NativeColorRow(
                        focusedField: $focusedField,
                        value: $r,
                        EDR: $EDR,
                        contrastingColor: contrastingColor,
                        field: .red,
                        step: sliderDetent.step,
                        isEDR: isEDR
                    )
                    
                    NativeColorRow(
                        focusedField: $focusedField,
                        value: $g,
                        EDR: $EDR,
                        contrastingColor: contrastingColor,
                        field: .green,
                        step: sliderDetent.step,
                        isEDR: isEDR
                    )
                    
                    NativeColorRow(
                        focusedField: $focusedField,
                        value: $b,
                        EDR: $EDR,
                        contrastingColor: contrastingColor,
                        field: .blue,
                        step: sliderDetent.step,
                        isEDR: isEDR
                    )
                }
                #if os(iOS)
                .padding(.horizontal, 24)
                #endif
                #if os(macOS)
                .safeAreaPadding()
                #endif
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .frame(maxWidth: 450, maxHeight: .infinity)
                #if os(macOS)
                .overlay{
                    VStack{
                        HStack{
                            Button{
                                // Inline sampler call: local funcs are not allowed
                                // inside a ViewBuilder branch.
                                NSColorSampler().show { sampledColor in
                                    guard let p3NSColor = sampledColor?.usingColorSpace(.displayP3) else { return }
                                    
                                    r = p3NSColor.redComponent
                                    g = p3NSColor.greenComponent
                                    b = p3NSColor.blueComponent
                                }
                            } label: {
                                Text("\(Image(systemName: "eyedropper.halffull"))").font(.title)
                                    .contrastingStyle(contrastingColor)
                            }
                            .buttonStyle(.borderless)
                            .safeAreaPadding()
                            
                            Spacer()
                        }
                        Spacer()
                    }
                }
                #endif
            }
        }
        .buttonStyle(.plain)
        .modifier(SavedColorsPresentation(
            showList: $showList,
            r: $r,
            g: $g,
            b: $b,
            EDR: $EDR,
            isEDR: $isEDR,
            hasShownEDRInfo: $hasShownEDRInfo
        ))
        .onChange(of: isEDR) { _, enabled in
            if enabled {
                // Show the explainer popup the first time HDR is enabled
                if !hasShownEDRInfo {
                    hasShownEDRInfo = true
                    showEDRInfo = true
                }
            } else {
                // Clamp values back into SDR range when HDR is disabled
                r = min(r, 1.0)
                g = min(g, 1.0)
                b = min(b, 1.0)
            }
        }
        .alert("Extended Dynamic Range", isPresented: $showEDRInfo) {
            Button("OK", role: .cancel) {
                withAnimation(.easeInOut(duration: edrAnimDuration)) {
                    hasShownEDRInfo = true
                    showEDRInfo = false
                }
            }
        } message: {
            Text("Values above 1.0 exceed standard display white. Actual luminance is non-deterministic and scales dynamically. Colors may clip or shift depending on device conditions")
        }
    }
    
    
}


// MARK: - TopControlBar

struct TopControlBar: View {
    @StateObject private var settings = SettingsMonitor()
    
    @Binding var isEDR: Bool
    @Binding var hasShownEDRInfo: Bool
    @Binding var showEDRInfo: Bool
    let contrastingColor: Color

    @AppStorage(SettingsKey.edrAnimDuration) private var edrAnimDuration: Double = SettingsDefaults.edrAnimDuration
    
    var body: some View {
        VStack {
            #if os(iOS)
            HStack {
                
                Spacer()
                
                if(hasShownEDRInfo == true){
                    Button{
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.clear)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                    .padding(-16)
                    .padding(.horizontal, 8)
                }
                
                Button{
                    if(hasShownEDRInfo == true){
                        withAnimation(.easeInOut(duration: edrAnimDuration)) {
                            isEDR.toggle()
                        }
                    } else {
                        showEDRInfo = true
                    }
                } label: {
                    Text("EDR")
                        .font(.system(size: 16, weight: isEDR ? .bold : .regular, design: .monospaced))
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 16)
                                .frame(height: 1.5)
                                .scaleEffect(x: !isEDR ? 1 : 0, anchor: .leading)
                        }
                        .contrastingStyle(contrastingColor)
                        .padding(.vertical, 16)
                        .contentShape(Rectangle())
                        .padding(.vertical, -16)
                }
                .selectionFeedback(trigger: isEDR)
                
                if(hasShownEDRInfo == true){
                    Button{
                        withAnimation(.easeInOut(duration: edrAnimDuration)) {
                            hasShownEDRInfo = false
                            isEDR = false
                        }
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 12, weight: .regular))
                            .contrastingStyle(contrastingColor)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                    .padding(-16)
                    .padding(.horizontal, 8)
                }
                
                Spacer()
            }
            
            // Only visible while at least one super-secret setting
            // differs from its factory default
            if settings.isModified {
                Button {
                    withAnimation(.easeInOut(duration: edrAnimDuration)) {
                        Settings.resetAll()
                    }
                } label: {
                    Text("RESET")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .fontWidth(.expanded)
                        .foregroundStyle(Color.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(contrastingColor.opacity(contrastingColor == .black ? 0.75 : 1.0), in: RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Reset super secret settings")
                .padding(16)
                .contentShape(Rectangle())
                .padding(-16)
                .transition(.opacity)
            }
            #endif
        }
    }
}

        
// MARK: - ColorControlBar

struct ColorControlBar: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var settings = SettingsMonitor()

    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    @Binding var EDR: Double

    @Binding var showList: Bool
    @Binding var sliderDetent: SliderDetent
    @Binding var isColorSaved: Bool
    @Binding var isEDR: Bool
    @Binding var hasShownEDRInfo: Bool
    @Binding var showEDRInfo: Bool
    @Binding var fullscreenAnimDuration: Double
    @Binding var edrAnimDuration: Double
    let contrastingColor: Color

    @AppStorage(SettingsKey.saveSpringResponse) private var saveSpringResponse: Double = SettingsDefaults.saveSpringResponse
    @AppStorage(SettingsKey.saveSpringDamping) private var saveSpringDamping: Double = SettingsDefaults.saveSpringDamping
    @AppStorage(SettingsKey.saveFeedbackDelay) private var saveFeedbackDelay: Double = SettingsDefaults.saveFeedbackDelay
    @AppStorage(SettingsKey.saveFadeDuration) private var saveFadeDuration: Double = SettingsDefaults.saveFadeDuration

    var body: some View {
        HStack {
            // Save Color Button
            Button {
                modelContext.insert(
                    SavedColor(red: r, green: g, blue: b, note: "")
                )

                withAnimation(.spring(response: saveSpringResponse, dampingFraction: saveSpringDamping)) {
                    isColorSaved = true
                }

                Task {
                    try? await Task.sleep(for: .seconds(saveFeedbackDelay))

                    withAnimation(.easeInOut(duration: saveFadeDuration)) {
                        isColorSaved = false
                    }
                }
            } label: {
                Image(systemName: isColorSaved ? "checkmark.circle" : "plus.circle")
                    .contentTransition(.symbolEffect(.replace))
                    .contrastingStyle(contrastingColor)
                    .font(.system(size: 24))
            }
            .padding(16)
            .contentShape(Rectangle())
            .padding(-16)
            .disabled(isColorSaved)
            .sensoryFeedback(.success, trigger: isColorSaved)

            Spacer()

            // Detent Cycle Button
            Button {
                sliderDetent = sliderDetent.next
            } label: {
                Text(sliderDetent.label)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .contrastingStyle(contrastingColor)
            }
            .padding(16)
            .contentShape(Rectangle())
            .padding(-16)
            .selectionFeedback(trigger: sliderDetent)
            
            #if os(macOS)
            
            HStack {
                // Only visible while at least one super-secret setting
                // differs from its factory default
                if settings.isModified {
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: edrAnimDuration)) {
                            Settings.resetAll()
                        }
                    } label: {
                        Text("RESET")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .fontWidth(.expanded)
                            .foregroundStyle(Color.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(contrastingColor.opacity(contrastingColor == .black ? 0.75 : 1.0), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                    .padding(-16)
                    .accessibilityLabel("Reset super secret settings")
                    .transition(.opacity)
                }
                
                Spacer()
                
                if(hasShownEDRInfo == true){
                    Button{
                        withAnimation(.easeInOut(duration: edrAnimDuration)) {
                            hasShownEDRInfo = false
                            isEDR = false
                        }
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .contrastingStyle(contrastingColor)
                    }
                    .padding(16)
                    .contentShape(Rectangle())
                    .padding(-16)
                }
                
                Button{
                    if(hasShownEDRInfo == true){
                        withAnimation(.easeInOut(duration: edrAnimDuration)) {
                            isEDR.toggle()
                        }
                    } else {
                        showEDRInfo = true
                    }
                } label: {
                    Text("EDR")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 16)
                                .frame(height: 1.5)
                                .scaleEffect(x: !isEDR ? 1 : 0, anchor: .leading)
                        }
                        .contrastingStyle(contrastingColor)
                }
                .selectionFeedback(trigger: isEDR)
                .padding(16)
                .contentShape(Rectangle())
                .padding(-16)
                
                
            }
            #endif

            Spacer()

            // Palette Button
            Button {
                showList.toggle()
            } label: {
                Image(systemName: "paintpalette")
                    .font(.system(size: 24))
                    .contrastingStyle(contrastingColor)
            }
            .padding(16)
            .contentShape(Rectangle())
            .padding(-16)
            .selectionFeedback(trigger: showList) { _, newValue in
                newValue
            }
        }
    }
}

// MARK: - NativeColorRow

struct NativeColorRow: View {
    @FocusState.Binding var focusedField: ColorField?
    @Binding var value: Double
    @Binding var EDR: Double
    
    let contrastingColor: Color
    let field: ColorField
    let step: Double?
    let isEDR: Bool

    @AppStorage(SettingsKey.sliderDeadzone) private var sliderDeadzone: Double = SettingsDefaults.sliderDeadzone
    @AppStorage(SettingsKey.fieldPrecision) private var fieldPrecision: Int = SettingsDefaults.fieldPrecision

    /// Maximum component value: 2.0 in HDR (EDR) mode, 1.0 in SDR
    private var maxValue: Double {
        isEDR ? EDR : 1.0
    }

    private var clampedValue: Binding<Double> {
        Binding(
            get: { value },
            set: { value = min(max($0, 0.0), maxValue) }
        )
    }

    private var sliderBinding: Binding<Double> {
        Binding(
            get: { value },
            set: { newValue in
                let clamped = min(max(newValue, 0.0), maxValue)
                let isBoundary = clamped == 0.0 || clamped == maxValue
                // Drop micro-updates unless snapping to an exact boundary
                guard (isBoundary && value != clamped) || abs(value - clamped) > sliderDeadzone else { return }
                value = clamped
            }
        )
    }

    var body: some View {
        HStack(spacing: 14) {
            if let step {
                Slider(value: sliderBinding, in: 0.0...maxValue, step: step)
                #if os(iOS)
                .tint(Color.white)
                #endif
            } else {
                Slider(value: sliderBinding, in: 0.0...maxValue)
                #if os(iOS)
                .tint(Color.white)
                #endif
            }

            TextField(
                "",
                value: clampedValue,
                format: .number.precision(.fractionLength(min(max(fieldPrecision, 0), 17)))
            )
            .textFieldStyle(.plain)
            .font(.system(size: 15, weight: .semibold, design: .monospaced))
            .multilineTextAlignment(.trailing)
            .padding(.horizontal, 10)
            .frame(width: 72, height: 36)
            .foregroundStyle(contrastingColor)
            .focused($focusedField, equals: field)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
        }
        // Fire sensory feedback only if not at the extreme ends
        // (the system already provides its own boundary detent, so we only handle internal steps)
        .selectionFeedback(trigger: value) { oldValue, newValue in
            step != nil &&
            focusedField == nil &&
            abs(oldValue - newValue) > sliderDeadzone &&
            newValue > 0.0 && newValue < maxValue // Skip boundaries to avoid doubling down on edge haptics
        }
    }
}

// MARK: - View Extensions

private extension View {
    @ViewBuilder
    func selectionFeedback<T: Equatable>(
        trigger: T,
        condition: ((T, T) -> Bool)? = nil
    ) -> some View {
        #if os(visionOS)
        if #available(visionOS 26.0, *) {
            if let condition {
                self.sensoryFeedback(.selection, trigger: trigger, condition: condition)
            } else {
                self.sensoryFeedback(.selection, trigger: trigger)
            }
        } else {
            self
        }
        #else
        if let condition {
            self.sensoryFeedback(.selection, trigger: trigger, condition: condition)
        } else {
            self.sensoryFeedback(.selection, trigger: trigger)
        }
        #endif
    }
    
}
