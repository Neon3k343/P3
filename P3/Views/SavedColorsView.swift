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

    var body: some View {
        VStack{
            List {
                ForEach(colors) { saved in
                    Button {
                        // Assign the tapped item to trigger the sheet
                        selectedColor = saved
                    } label: {
                        HStack {
                            Circle()
                                .fill(Color(edrDisplayP3: saved.red,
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
                isExpanded: selectedDetent == .large
            )
            .presentationDetents([.medium, .large], selection: $selectedDetent)
        }
        
    }
    
    private func deleteTask(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(colors[index])
        }
    }
}

// MARK: - ColorDetailView

struct ColorDetailView: View {
    @Bindable var savedColor: SavedColor
    let isExpanded: Bool

    @State private var isEditing = false
    @State private var isSwiftUICopied = false
    @State private var isCSSCopied = false
    @FocusState private var isNoteFocused: Bool

    @AppStorage(SettingsKey.expandAnimDuration) private var expandAnimDuration: Double = SettingsDefaults.expandAnimDuration
    @AppStorage(SettingsKey.saveSpringResponse) private var saveSpringResponse: Double = SettingsDefaults.saveSpringResponse
    @AppStorage(SettingsKey.saveSpringDamping) private var saveSpringDamping: Double = SettingsDefaults.saveSpringDamping
    @AppStorage(SettingsKey.saveFeedbackDelay) private var saveFeedbackDelay: Double = SettingsDefaults.saveFeedbackDelay
    @AppStorage(SettingsKey.saveFadeDuration) private var saveFadeDuration: Double = SettingsDefaults.saveFadeDuration

    var body: some View {
        VStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(edrDisplayP3: savedColor.red, green: savedColor.green, blue: savedColor.blue))
                .aspectRatio(1, contentMode: .fit)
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

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        
                        Text("Copy as:")
                        
                        Spacer()
                        
                        // MARK: SwiftUI
                        Button {
                            #if os(iOS)
                            UIPasteboard.general.string = "Color(.displayP3, red: \(savedColor.red), green: \(savedColor.green), blue: \(savedColor.blue))"
                            #elseif os(macOS)
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString("Color(.displayP3, red: \(savedColor.red), green: \(savedColor.green), blue: \(savedColor.blue))", forType: .string)
                            #endif

                            withAnimation(.spring(response: saveSpringResponse, dampingFraction: saveSpringDamping)) {
                                isSwiftUICopied = true
                            }

                            Task {
                                try? await Task.sleep(for: .seconds(saveFeedbackDelay))

                                withAnimation(.easeInOut(duration: saveFadeDuration)) {
                                    isSwiftUICopied = false
                                }
                            }
                        } label: {
                            Text("SwiftUI")
                            Image(systemName: isSwiftUICopied ? "checkmark" : "doc.on.doc")
                                .contentTransition(.symbolEffect(.replace))
                                .frame(width: 20)
                        }
                        .disabled(isSwiftUICopied)
                        .sensoryFeedback(.success, trigger: isSwiftUICopied)
                        
                        Divider()
                        
                        // MARK: CSS
                        Button {
                            #if os(iOS)
                            UIPasteboard.general.string = "color(display-p3 \(savedColor.red) \(savedColor.green) \(savedColor.blue))"
                            #elseif os(macOS)
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString("Color(.displayP3, red: \(savedColor.red), green: \(savedColor.green), blue: \(savedColor.blue))", forType: .string)
                            #endif

                            withAnimation(.spring(response: saveSpringResponse, dampingFraction: saveSpringDamping)) {
                                isCSSCopied = true
                            }

                            Task {
                                try? await Task.sleep(for: .seconds(saveFeedbackDelay))

                                withAnimation(.easeInOut(duration: saveFadeDuration)) {
                                    isCSSCopied = false
                                }
                            }
                        } label: {
                            Text("CSS")
                            Image(systemName: isCSSCopied ? "checkmark" : "doc.on.doc")
                                .contentTransition(.symbolEffect(.replace))
                                .frame(width: 20)
                        }
                        .disabled(isCSSCopied)
                        .sensoryFeedback(.success, trigger: isCSSCopied)
                    }
                    .font(.system(size: 16))
                    .frame(maxHeight: 16)
                    .padding(.bottom, 4)
                    
                    Divider()
                        
                    HStack {
                        Text("Note")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Button(isEditing ? "Done" : "Edit") {
                            isEditing.toggle()
                        }
                        .font(.subheadline.weight(.medium))
                    }

                    // Single element: plain style + matching typography so layout never shifts
                    TextField("No note", text: $savedColor.note, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.body)
                        .foregroundStyle(
                            savedColor.note.isEmpty && !isEditing ? .secondary : .primary
                        )
                        .focused($isNoteFocused)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)
                .padding(.top, 8)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            Spacer(minLength: 0)
        }
        .animation(.easeInOut(duration: expandAnimDuration), value: isExpanded)
        .onChange(of: isEditing) { _, editing in
            isNoteFocused = editing
        }
        .onChange(of: isNoteFocused) { _, focused in
            isEditing = focused
        }
        .onChange(of: isExpanded) { _, expanded in
            if !expanded {
                isEditing = false
                isNoteFocused = false
            }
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

