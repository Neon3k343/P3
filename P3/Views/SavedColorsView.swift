//
//  SavedColorsView.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import SwiftUI
import SwiftData

// MARK: - SavedColorsView

struct SavedColorsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedColor.createdAt, order: .reverse)
    private var colors: [SavedColor]
    
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double
    @Binding var EDR: Double
    
    @State private var selectedColor: SavedColor?
    @State private var selectedDetent: PresentationDetent = .medium
    @State private var isCreditsLegalPresent: Bool = false

    /// Favorites first, then newest first within each group
    private var sortedColors: [SavedColor] {
        colors.sorted { lhs, rhs in
            if lhs.isFavorite != rhs.isFavorite {
                return lhs.isFavorite
            }
            return lhs.createdAt > rhs.createdAt
        }
    }

    var body: some View {
        VStack{
            List {
                ForEach(sortedColors) { saved in
                    Button {
                        // Assign the tapped item to trigger the sheet
                        selectedColor = saved
                    } label: {
                        HStack {
                            Image(systemName: saved.isFavorite ? "star.fill" : "circle.fill")
                                .foregroundStyle(Color(edrDisplayP3: saved.red,
                                            green: saved.green,
                                            blue: saved.blue))
                                .frame(width: 16, height: 16)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(singleLinePreview(for: saved.note))
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                
                                Text(saved.createdAt.formatted(
                                    date: .abbreviated,
                                    time: .shortened
                                ))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.forward")
                                .opacity(0.5)
                        }
                        .contentShape(Rectangle())
                        
                    }
                    // Keeps the text from turning default button-blue
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteTask)
            }
            .backgroundStyle(Color.white)
            
            Button {
                isCreditsLegalPresent = true
            } label: {
                Image(systemName: "info.circle")
                Text("Credits & Legal")
            }
            .sheet(isPresented: $isCreditsLegalPresent) {
                CreditsLegalView(EDR: $EDR)
                    .presentationDragIndicator(.visible)
            }
        }
        .sheet(item: $selectedColor, onDismiss: {
            // Reset back to .medium so the next tap always opens at half-height
            selectedDetent = .medium
        }) { color in
            ColorDetailView(
                savedColor: color,
                selectedDetent: $selectedDetent
            )
            .presentationDetents([.medium, .large], selection: $selectedDetent)
        }
        
    }
    
    private func deleteTask(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sortedColors[index])
        }
    }
}

// MARK: - ColorDetailView

struct ColorDetailView: View {
    @Bindable var savedColor: SavedColor
    @Binding var selectedDetent: PresentationDetent

    @State private var isEditing = false
    @FocusState private var isNoteFocused: Bool

    @AppStorage(SettingsKey.expandAnimDuration) private var expandAnimDuration: Double = SettingsDefaults.expandAnimDuration

    var body: some View {
        VStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(edrDisplayP3: savedColor.red, green: savedColor.green, blue: savedColor.blue))
                .aspectRatio(sqrt(2), contentMode: .fit)
                .padding(.horizontal)
                .padding(.top)

            HStack {
                Text(formattedComponent(savedColor.red))
                Spacer()
                Text(formattedComponent(savedColor.green))
                Spacer()
                Text(formattedComponent(savedColor.blue))
                
            }
            .font(.system(size: 15, weight: .semibold, design: .monospaced))
            .padding(.horizontal, 48)
            
            VStack(alignment: .leading, spacing: 8) {
                
                Divider()
                
                HStack {
                    
                    Text("Copy as:")
                    
                    Spacer()
                    
                    CopyButton(savedColor: savedColor)
                }
                .font(.system(size: 16))
                .padding(.bottom, 4)
                
                Divider()
                
                HStack {
                    Text("Note")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Button(isEditing ? "Done" : "Edit") {
                        withAnimation(Animation.easeInOut(duration: expandAnimDuration)) {
                            isEditing.toggle()
                        }
                    }
                    .font(.subheadline.weight(.medium))
                }
                
                // Single element: plain style + matching typography so layout never shifts
                HStack{
                    TextField("No note", text: $savedColor.note, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.body)
                        .foregroundStyle(
                            savedColor.note.isEmpty && !isEditing ? .secondary : .primary
                        )
                        .focused($isNoteFocused)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Button {
                        savedColor.isFavorite.toggle()
                    } label: {
                        Image(systemName: savedColor.isFavorite ? "star.fill" : "star")
                    }
                    .foregroundStyle(savedColor.isFavorite ? Color(edrDisplayP3: savedColor.red, green: savedColor.green, blue: savedColor.blue) : Color.primary)
                }
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)

            Spacer(minLength: 0)
        }
        .animation(.easeInOut(duration: expandAnimDuration), value: selectedDetent)
        .onChange(of: isEditing) { _, editing in
            isNoteFocused = editing
            selectedDetent = .large
        }
        .onChange(of: isNoteFocused) { _, focused in
            isEditing = focused
            selectedDetent = .large
        }
        .onChange(of: selectedDetent == .large) { _, expanded in
            if !expanded {
                isEditing = false
                isNoteFocused = false
            } else if expanded {
                isEditing = true
                isNoteFocused = true
            }
        }
    }
}

struct CopyButton: View {
    
    let savedColor: SavedColor
    
    /// Copy format options shown in the picker
    enum CopyFormat: String, CaseIterable, Identifiable {
        case swiftUI = "SwiftUI"
        case css = "CSS"
        case colorsetJSON = ".colorset JSON"
        case custom = "Custom"
        
        var id: Self { self }
    }
    
    @State private var format: CopyFormat = .swiftUI
    @State private var isCopied = false
    
    @AppStorage(SettingsKey.saveSpringResponse) private var saveSpringResponse: Double = SettingsDefaults.saveSpringResponse
    @AppStorage(SettingsKey.saveSpringDamping) private var saveSpringDamping: Double = SettingsDefaults.saveSpringDamping
    @AppStorage(SettingsKey.saveFeedbackDelay) private var saveFeedbackDelay: Double = SettingsDefaults.saveFeedbackDelay
    @AppStorage(SettingsKey.saveFadeDuration) private var saveFadeDuration: Double = SettingsDefaults.saveFadeDuration
    
    /// The saved color rendered in the currently selected format
    private var colorString: String {
        switch format {
        case .swiftUI:
            return String(
                format: "Color(.displayP3, red: %.3f, green: %.3f, blue: %.3f)",
                savedColor.red,
                savedColor.green,
                savedColor.blue
            )
        case .css:
            return String(
                format: "color(display-p3 %.3f %.3f %.3f)",
                savedColor.red,
                savedColor.green,
                savedColor.blue
            )

        case .colorsetJSON:
            return String(
                format:
                """
                {
                  "colors" : [
                    {
                      "color" : {
                        "color-space" : "display-p3",
                        "components" : {
                          "alpha" : "1.000",
                          "blue" : "%.3f",
                          "green" : "%.3f",
                          "red" : "%.3f"
                        }
                      },
                      "idiom" : "universal"
                    }
                  ],
                  "info" : {
                    "author" : "xcode",
                    "version" : 1
                  }
                }
                """,
                
                savedColor.green,
                savedColor.blue,
                savedColor.red
            )
            
        case .custom:
            return "Custom"
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Picker("Format", selection: $format) {
                ForEach(CopyFormat.allCases) { copyFormat in
                    Text(copyFormat.rawValue).tag(copyFormat)
                }
            }
            .foregroundColor(Color.primary)
            .tint(.primary)
            .pickerStyle(.menu)
            .labelsHidden()
            .fixedSize()
            
            Button {
                #if os(iOS)
                UIPasteboard.general.string = colorString
                #elseif os(macOS)
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(colorString, forType: .string)
                #endif

                withAnimation(.spring(response: saveSpringResponse, dampingFraction: saveSpringDamping)) {
                    isCopied = true
                }

                Task {
                    try? await Task.sleep(for: .seconds(saveFeedbackDelay))

                    withAnimation(.easeInOut(duration: saveFadeDuration)) {
                        isCopied = false
                    }
                }
            } label: {
                Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 20)
            }
            .buttonStyle(.borderless)
            .disabled(isCopied)
            .sensoryFeedback(.success, trigger: isCopied)
        }
    }
}

// MARK: FormatEditorView

struct FormatEditorView: View {
    
    var body: some View {
        VStack(spacing: 16) {
            TextField("No note", text: CopyFormat.custom, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.body)
                .foregroundStyle(.primary)
                .focused(CopyFormat.custom)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}


// MARK: - Helper Functions

private func formattedComponent(_ value: Double) -> String {
    value.formatted(
        .number
            .locale(.autoupdatingCurrent)
            .precision(.fractionLength(3))
    )
}

private func singleLinePreview(for note: String) -> String {
    let cleaned = note
        .components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { !$0.isEmpty }
        .joined(separator: " ")

    return cleaned.isEmpty ? "No note" : cleaned
}

extension Bundle {
    var appIcon: Image {
        #if os(macOS)
        return Image(nsImage: NSApplication.shared.applicationIconImage)
        #elseif os(iOS)
        if let icons = infoDictionary?["CFBundleIcons"] as? [String: Any],
           let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
           let files = primary["CFBundleIconFiles"] as? [String],
           let iconName = files.last,
           let uiImage = UIImage(named: iconName) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "app.fill")
        #endif
    }
}


#Preview {
    ContentView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0), EDR: .constant(2.0))
        .modelContainer(for: SavedColor.self, inMemory: true)
}

