import SwiftUI
import SwiftData

// MARK: - Main View
struct P3View: View {
    @Environment(\.modelContext) private var modelContext
    @FocusState.Binding var isInputFocused: Bool
    @Binding var isFullScreen: Bool
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    
    @State private var isiOS26: Bool = false
    @State private var showList: Bool = false
//    @State private var backgroundColor: Color = Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)

    private var p3Color: Color {
        Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(p3Color)
                .ignoresSafeArea()
                .onTapGesture {
                    if isInputFocused {
                        isInputFocused = false
                    } else {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isFullScreen.toggle()
                        }
                    }
                }
                #if os(macOS)
                .onChange(of: isFullScreen) { _, newValue in
                    if newValue {
                        FullscreenController.shared.enter(
                            onExit: { isFullScreen = false }
                        ) {
                            Color(p3Color)
                        }
                    } else {
                        FullscreenController.shared.exit()
                    }
                }
                #endif
            
            if !isFullScreen {
                VStack(spacing: 16) {
                    
                    Spacer()
                    
                    HStack(){
                        Button(){
                            modelContext.insert(
                                SavedColor(red: r, green: g, blue: b, note: "")
                            )
                            print(r, g, b, "\n")
                        } label: {
                            Image(systemName: "plus.circle")
                                .foregroundStyle(Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0).contrasting())
                                .font(.system(size: 24))
                                .opacity((Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0).contrasting() == .black) ? 0.5 : 1.0)
                        }   .padding(.horizontal)
                            .contentShape(Rectangle())
                        
                        Spacer()
                        
                        Button(){
                            showList.toggle()
                        } label: {
                            Image(systemName: "paintpalette")
                                .foregroundStyle(Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0).contrasting())
                                .font(.system(size: 24))
                                .opacity((Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0).contrasting() == .black) ? 0.5 : 1.0)
                        }   .padding(.horizontal)
                            .contentShape(Rectangle())
                    }
                    
                    NativeColorRow(value: $r, isFocused: $isInputFocused)
                    NativeColorRow(value: $g, isFocused: $isInputFocused)
                    NativeColorRow(value: $b, isFocused: $isInputFocused)
                }
                #if os(iOS)
                .padding(.horizontal, 24)
                #endif
                // macOS: Press Esc to exit full screen
                #if os(macOS)
                .safeAreaPadding()
                #endif
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .frame(maxWidth: 400, maxHeight: .infinity)
            }
        }.sheet(isPresented: $showList) {
            SavedColorsView(r: $r, g: $g, b: $b)
            .presentationDetents([.medium, .large])
        }
        
        // iOS: Hide status bar and home indicator
        #if os(iOS)
        .statusBarHidden(true)
        .persistentSystemOverlays(isFullScreen ? .hidden : .visible)
        #endif
        // macOS: Press Esc to exit full screen
        #if os(macOS)
        .onExitCommand {
            if isFullScreen {
                withAnimation { isFullScreen = false }
            }
        }
        #endif
    }
}

// MARK: - Slider and Input
struct NativeColorRow: View {
    
    private var clampedValue: Binding<Double> {Binding(get: { value },set: { value = min(max($0, 0.0), 1.0) })}
    
    @Binding var value: Double
    @FocusState.Binding var isFocused: Bool

    var body: some View {
        HStack(spacing: 14) {
            // 1. Native SwiftUI Slider
            Slider(value: $value, in: 0.0...1.0)
                #if os(iOS)
                .tint(Color.white)
                #endif

            // 2. Native SwiftUI TextField (3 decimal places precision)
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
            .focused($isFocused)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
        }
    }
}

#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0))
        .modelContainer(for: SavedColor.self, inMemory: true)
}
