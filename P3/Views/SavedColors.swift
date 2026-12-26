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
    @Binding var isEDR: Bool
    @Binding var hasShownEDRInfo: Bool
    @Binding var showList: Bool
    
    @State private var selectedColor: SavedColor?
    @State private var selectedDetent: PresentationDetent = .medium
    @State private var isCreditsLegalPresent: Bool = false
    @State private var isSettingsPresent: Bool = false
    @State private var isSuperSecretSettingsPresent: Bool = false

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
        NavigationStack{
            Form {
                ForEach(sortedColors) { saved in
                    DisclosureGroup {
                        withAnimation {
                            ColorDetailView(
                                savedColor: saved,
                                r: $r,
                                g: $g,
                                b: $b
                            )
                            .listRowInsets(EdgeInsets())
                            #if os(iOS)
                            .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 20))
                            #elseif os(macOS)
                            .ignoresSafeArea()
                            #endif
                        }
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
                        }
                        .contentShape(Rectangle())
                        
                    }
                    // Keeps the text from turning default button-blue
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteTask)
                
                Section{
                    
                    #if os(macOS)
                    DisclosureGroup {
                        withAnimation {
                            SettingsView(EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, isSuperSecretSettingsPresent: $isSuperSecretSettingsPresent)
                        }
                    } label: {
                        HStack{
                            Image(systemName: "gear.circle")
                            Text("Settings")
                        }
                        .foregroundStyle(Color.primary)
                    }
                    .buttonStyle(.plain)
                    #elseif os(iOS)
                    Button() {
                        isSettingsPresent = true
                    } label: {
                        HStack{
                            Image(systemName: "gear.circle")
                            Text("Settings")
                        }
                        .foregroundStyle(Color.primary)
                    }
                    .buttonStyle(.plain)
                    #endif
                }
            }
            .formStyle(.grouped)
            .navigationDestination(isPresented: $isSettingsPresent) {
                // isStandalone: false — this NavigationStack above hosts both
                // SettingsView and its SuperSecretSettings destination, so the
                // inner stack isn't created (nested stacks are broken on macOS).
                SettingsView(EDR: $EDR, isEDR: $isEDR, hasShownEDRInfo: $hasShownEDRInfo, isSuperSecretSettingsPresent: $isSuperSecretSettingsPresent, isStandalone: false)
            }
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

    // Bindings to the main view's color values, so a tap can load the saved color
    @Binding var r: Double
    @Binding var g: Double
    @Binding var b: Double

    @State private var isEditing = false
    @FocusState private var isNoteFocused: Bool

    @AppStorage(SettingsKey.expandAnimDuration) private var expandAnimDuration: Double = SettingsDefaults.expandAnimDuration

    var body: some View {
        VStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(edrDisplayP3: savedColor.red, green: savedColor.green, blue: savedColor.blue))
                .aspectRatio(sqrt(2), contentMode: .fit)
                .padding(.top)
                .onTapGesture {
                    // Load this saved color into the P3View preview
                    r = savedColor.red
                    g = savedColor.green
                    b = savedColor.blue
                }
            
            VStack(){
                HStack {
                    Text(formattedComponent(savedColor.red))
                    Spacer()
                    Text(formattedComponent(savedColor.green))
                    Spacer()
                    Text(formattedComponent(savedColor.blue))
                    
                }
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                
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
                
            }
            .padding(.horizontal, 16)
                

            Spacer(minLength: 0)
        }
        .onChange(of: isEditing) { _, editing in
            isNoteFocused = editing
        }
//        .onChange(of: selectedDetent == .large) { _, expanded in
//            if !expanded {
//                isEditing = false
//                isNoteFocused = false
//            }
//        }
    }
}

struct CopyButton: View {
    
    var savedColor: SavedColor
    
    @State private var format: CopyFormat = .swiftUI
    /// The format that was selected before the user tapped "Custom"
    @State private var formatBeforeCustom: CopyFormat = .swiftUI
    /// Non-nil while the format editor sheet is open
    @State private var editorToken: EditorToken?
    @State private var isCopied = false
    
    @AppStorage(SettingsKey.customCopyFormats) private var customFormatsJSON: String = ""
    @AppStorage(SettingsKey.saveSpringResponse) private var saveSpringResponse: Double = SettingsDefaults.saveSpringResponse
    @AppStorage(SettingsKey.saveSpringDamping) private var saveSpringDamping: Double = SettingsDefaults.saveSpringDamping
    @AppStorage(SettingsKey.saveFeedbackDelay) private var saveFeedbackDelay: Double = SettingsDefaults.saveFeedbackDelay
    @AppStorage(SettingsKey.saveFadeDuration) private var saveFadeDuration: Double = SettingsDefaults.saveFadeDuration
    
    /// User-defined formats decoded from storage
    private var customFormats: [CopyFormat] {
        guard let data = customFormatsJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([CopyFormat].self, from: data)
        else { return [] }
        return decoded
    }
    
    /// Everything shown in the picker: built-ins first, then saved
    /// custom formats, with the "Custom" editor option always last
    private var allFormats: [CopyFormat] {
        CopyFormat.builtIn + customFormats + [CopyFormat.custom]
    }
    
    /// The saved color rendered in the currently selected format
    private var colorString: String {
        format.rendered(
            red: savedColor.red,
            green: savedColor.green,
            blue: savedColor.blue
        )
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Picker("Format", selection: $format) {
                ForEach(allFormats) { copyFormat in
                    Text(copyFormat.name).tag(copyFormat)
                }
            }
            .foregroundColor(Color.primary)
            .tint(.primary)
            .pickerStyle(.menu)
            .labelsHidden()
            .fixedSize()
            .onChange(of: format) { oldFormat, newFormat in
                // Tapping "Custom" opens the editor instead of selecting it
                if newFormat.id == CopyFormat.custom.id {
                    formatBeforeCustom = oldFormat
                    editorToken = EditorToken()
                }
            }
            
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
            .disabled(isCopied || format.id == CopyFormat.custom.id)
            .sensoryFeedback(.success, trigger: isCopied)
        }
        .sheet(item: $editorToken, onDismiss: {
            // If the editor was dismissed without saving, revert the selection
            if format.id == CopyFormat.custom.id {
                format = formatBeforeCustom
            }
        }) { _ in
            TemplateEditorView(
                onSave: { name, template in
                    saveCustomFormat(name: name, template: template)
                },
                savedColor: savedColor
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    /// Adds a new custom format, persists it, and selects it
    private func saveCustomFormat(name: String, template: String) {
        var formats = customFormats
        let newFormat = CopyFormat(
            id: UUID().uuidString,
            name: name,
            template: template
        )
        formats.append(newFormat)
        
        if let data = try? JSONEncoder().encode(formats),
           let json = String(data: data, encoding: .utf8)
        {
            customFormatsJSON = json
        }
        
        format = newFormat
    }
}

/// Token used to present the format editor sheet
private struct EditorToken: Identifiable {
    let id = UUID()
}

// MARK: TemplateEditorView

/// Lets the user define a named copy format using `{r}`, `{g}` and `{b}`
/// placeholders, then save it as a new custom format.
struct TemplateEditorView: View {
    
    let onSave: (String, String) -> Void
    var savedColor: SavedColor
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var template: String = "{r}, {g}, {b}"
    @State private var isPreviewVisible: Bool = false
    @FocusState private var isTemplateFocused: Bool
    
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !template.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    /// Live preview of the template with a sample color substituted in
    private var preview: String {
        template
            .replacingOccurrences(of: "{r}", with: String(format: "%.3f", savedColor.red))
            .replacingOccurrences(of: "{g}", with: String(format: "%.3f", savedColor.green))
            .replacingOccurrences(of: "{b}", with: String(format: "%.3f", savedColor.blue))
    }
    
    var body: some View {
        
        NavigationStack {
        VStack(spacing: 20) {
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Name")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                TextField("My format", text: $name)
                    .textFieldStyle(.plain)
            }
            .safeAreaPadding(.top)
            
            if !isPreviewVisible{
                VStack(alignment: .leading, spacing: 4) {
                    
                    HStack{
                        Text("Use {r}, {g} and {b} for the red, green and blue values.")
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Button(){
                            isPreviewVisible = true
                        } label: {
                            Text("Preview")
                        }
                    }
                    .font(.caption)
                    
                    TextEditor(text: $template)
                        .scrollContentBackground(.hidden)
                        .font(.system(.body, design: .monospaced))
                        .focused($isTemplateFocused)
                        .frame(maxHeight: .infinity, alignment: .init(horizontal: .leading, vertical: .top))
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack{
                        Text("Preview")
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Button(){
                            isPreviewVisible = false
                        } label: {
                            Text("Edit")
                        }
                    }
                    .font(.caption)
                    
                    Text(preview.isEmpty ? "Preview" : preview)
                        .textFieldStyle(.plain)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxHeight: .infinity, alignment: .init(horizontal: .leading, vertical: .top))
                }
            }
        }
        .padding()
        .navigationTitle("Custom Format")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            #if os(iOS)
            // Top-left button
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            
            // Top-right button
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    onSave(
                        name.trimmingCharacters(in: .whitespaces),
                        template
                    )
                    dismiss()
                }
                .disabled(!canSave)
            }
            #else
            // macOS doesn't support the cancellation/confirmation placements
            ToolbarItem(placement: .primaryAction) {
                Button("Save") {
                    onSave(
                        name.trimmingCharacters(in: .whitespaces),
                        template
                    )
                    dismiss()
                }
                .disabled(!canSave)
            }
            #endif
        }
        }
    }
}

// MARK: FormatEditorView

struct FormatEditorView: View {
    @Binding var template: String
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 16) {
            TextField("No note", text: $template, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.body)
                .foregroundStyle(.primary)
                .focused($isFocused)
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
