import SwiftUI
import SwiftData

// 1. Define an enum to identify which field has focus
enum ColorField: Hashable {
    case red, green, blue
}

enum SliderDetent: CaseIterable {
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

// MARK: - Main View
struct P3View: View {
    @Environment(\.modelContext) private var modelContext
    @FocusState.Binding var focusedField: ColorField?
    @Binding var isFullScreen: Bool
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    
    @State private var sliderDetent: SliderDetent = .none // <-- Detent state
    @State private var isiOS26: Bool = false
    @State private var showList: Bool = false
    @State private var isColorSaved: Bool = false

    private var p3Color: Color {
        Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(p3Color)
                .ignoresSafeArea()
                .onTapGesture {
                    if focusedField != nil {
                        focusedField = nil
                    } else {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isFullScreen.toggle()
                        }
                    }
                }
            
            if !isFullScreen {
                VStack(spacing: 16) {
                    Spacer()
                    
                    ColorControlBar(
                        r: r,
                        g: g,
                        b: b,
                        showList: $showList,
                        sliderDetent: $sliderDetent,
                        isColorSaved: $isColorSaved
                        
                    )
                    
                    // Pass the step down
                    NativeColorRow(value: $r, field: .red, focusedField: $focusedField, step: sliderDetent.step)
                    NativeColorRow(value: $g, field: .green, focusedField: $focusedField, step: sliderDetent.step)
                    NativeColorRow(value: $b, field: .blue, focusedField: $focusedField, step: sliderDetent.step)
                }
                #if os(iOS)
                .padding(.horizontal, 24)
                #endif
                #if os(macOS)
                .safeAreaPadding()
                #endif
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .frame(maxWidth: 400, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showList) {
            SavedColorsView(r: $r, g: $g, b: $b)
                .presentationDetents([.medium, .large])
        }
    }
}


// MARK: - ColorControlBar
import SwiftUI
import SwiftData

struct ColorControlBar: View {
    @Environment(\.modelContext) private var modelContext

    let r: Double
    let g: Double
    let b: Double

    @Binding var showList: Bool
    @Binding var sliderDetent: SliderDetent
    @Binding var isColorSaved: Bool

    private var p3Color: Color {
        Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)
    }

    private var contrastingColor: Color {
        p3Color.contrasting()
    }

    var body: some View {
        HStack {
            // Save Color Button
            Button {
                modelContext.insert(
                    SavedColor(red: r, green: g, blue: b, note: "")
                )

                withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                    isColorSaved = true
                }

                Task {
                    try? await Task.sleep(for: .seconds(0.6))

                    withAnimation(.easeInOut(duration: 0.15)) {
                        isColorSaved = false
                    }
                }
            } label: {
                Image(systemName: isColorSaved ? "checkmark.circle" : "plus.circle")
                    .contentTransition(.symbolEffect(.replace))
                    .foregroundStyle(contrastingColor)
                    .font(.system(size: 24))
                    .opacity(contrastingColor == .black ? 0.5 : 1.0)
                    .contentShape(Rectangle())
                    .padding(16)
            }
            .padding(-16)
            .disabled(isColorSaved)
            .sensoryFeedback(.selection, trigger: isColorSaved) { _, newValue in
                newValue
            }

            Spacer()

            // Detent Cycle Button
            Button {
                sliderDetent = sliderDetent.next
            } label: {
                Text(sliderDetent.label)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(contrastingColor)
                    .opacity(contrastingColor == .black ? 0.5 : 1.0)
                    .contentShape(Rectangle())
                    .padding(16)
            }
            .padding(-16)
            .sensoryFeedback(.selection, trigger: sliderDetent)

            Spacer()

            // Palette Button
            Button {
                showList.toggle()
            } label: {
                Image(systemName: "paintpalette")
                    .foregroundStyle(contrastingColor)
                    .font(.system(size: 24))
                    .opacity(contrastingColor == .black ? 0.5 : 1.0)
                    .contentShape(Rectangle())
                    .padding(16)
            }
            .padding(-16)
            .sensoryFeedback(.selection, trigger: showList) { _, newValue in
                newValue
            }
        }
        .padding(.horizontal)
    }
}


// MARK: - Slider and Input
struct NativeColorRow: View {
    @Binding var value: Double
    let field: ColorField
    @FocusState.Binding var focusedField: ColorField?
    let step: Double?

    // 1. Clamping for the TextField
    private var clampedValue: Binding<Double> {
        Binding(
            get: { value },
            set: { value = min(max($0, 0.0), 1.0) }
        )
    }

    // 2. Dedicated Slider binding that filters out boundary spam
    private var sliderBinding: Binding<Double> {
        Binding(
            get: { value },
            set: { newValue in
                let clamped = min(max(newValue, 0.0), 1.0)
                // Drop micro-updates if already at the boundary or value hasn't meaningfully changed
                guard abs(value - clamped) > 0.0001 else { return }
                value = clamped
            }
        )
    }

    var body: some View {
        HStack(spacing: 14) {
            // 3. Providing the label closure: Text("") fixes the native Apple boundary bug
            if let step {
                Slider(value: sliderBinding, in: 0.0...1.0, step: step) {
                    Text("Value")
                }
                #if os(iOS)
                .tint(Color.white)
                #endif
            } else {
                Slider(value: sliderBinding, in: 0.0...1.0) {
                    Text("Value")
                }
                #if os(iOS)
                .tint(Color.white)
                #endif
            }

            TextField(
                "",
                value: clampedValue,
                format: .number.precision(.fractionLength(3))
            )
            .textFieldStyle(.plain)
            .font(.system(size: 15, weight: .semibold, design: .monospaced))
            .multilineTextAlignment(.trailing)
            .foregroundColor(.black)
            .padding(.horizontal, 10)
            .frame(width: 72, height: 36)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.45))
            )
            .focused($focusedField, equals: field)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
        }
        // 4. Fire sensory feedback only if not at the extreme ends
        // (the system already provides its own boundary detent, so we only handle internal steps)
        .sensoryFeedback(trigger: value) { oldValue, newValue in
            guard step != nil,
                  focusedField == nil,
                  abs(oldValue - newValue) > 0.0001,
                  newValue > 0.0 && newValue < 1.0 // Skip boundaries to avoid doubling down on edge haptics
            else {
                return nil
            }
            return .selection
        }
    }
}

#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0))
        .modelContainer(for: SavedColor.self, inMemory: true)
}
