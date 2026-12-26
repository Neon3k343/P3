//
//  SettingsView.swift
//  P3
//
//  Created by Hubert  Greszta on 22/12/2026.
//

import SwiftUI

struct SettingsView: View {
    
    @AppStorage(SettingsKey.edrAnimDuration) private var edrAnimDuration: Double = SettingsDefaults.edrAnimDuration
    @AppStorage(SettingsKey.customCopyFormats) private var customFormatsJSON: String = ""
    @StateObject private var settings = SettingsMonitor()
    
    @State var isAlertPresented: Bool = false
    
    @Binding var EDR: Double
    @Binding var isEDR: Bool
    @Binding var hasShownEDRInfo: Bool
    @Binding var isSuperSecretSettingsPresent: Bool
    
    /// Wraps the content in its own NavigationStack when presented standalone.
    /// Pass `false` when the caller already provides an enclosing
    /// NavigationStack — nested stacks are unreliable on macOS, and the
    /// navigationDestination below must register on the outer stack instead.
    var isStandalone: Bool = true
    
    private var customFormats: [CopyFormat] {
        guard let data = customFormatsJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([CopyFormat].self, from: data)
        else { return [] }
        return decoded
    }
    
    private var allFormats: [CopyFormat] {
        CopyFormat.builtIn + customFormats
    }
    
    private func saveCustomFormats(_ formats: [CopyFormat]) {
        if let data = try? JSONEncoder().encode(formats),
           let json = String(data: data, encoding: .utf8) {
            customFormatsJSON = json
        }
    }
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }
    
    private func addCustomFormat(name: String, template: String) {
        var formats = customFormats
        let newFormat = CopyFormat(
            id: UUID().uuidString,
            name: name,
            template: template
        )
        formats.append(newFormat)
        saveCustomFormats(formats)
    }
    
    private func updateCustomFormat(id: String, name: String, template: String) {
        var formats = customFormats
        guard let index = formats.firstIndex(where: { $0.id == id }) else { return }
        formats[index].name = name
        formats[index].template = template
        saveCustomFormats(formats)
    }
    
    private func deleteCustomFormat(id: String) {
        var formats = customFormats
        formats.removeAll { $0.id == id }
        saveCustomFormats(formats)
    }
    
    var body: some View {
        if isStandalone {
            NavigationStack {
                settingsContent
            }
        } else {
            settingsContent
        }
    }
    
    private var settingsContent: some View {
        VStack {
            settingsFormContent
                .formStyle(.grouped)
        }
        .alert("Reset All Settings?", isPresented: $isAlertPresented) {
            Button("OK", role: .destructive) {
                withAnimation(.easeInOut(duration: edrAnimDuration)) {
                    Settings.resetAll()
                }
            }
        }
        .navigationTitle("Settings")
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .navigationDestination(isPresented: $isSuperSecretSettingsPresent) {
            SuperSecretSettingsView(EDR: $EDR)
        }
    }

    @ViewBuilder
    private var settingsFormContent: some View {
        Form {
            Section() {
                DisclosureGroup {
                    ForEach(allFormats) { template in
                        DisclosureGroup {
                            InlineTemplateEditorView(
                                format: template,
                                onSave: { name, newTemplate in
                                    updateCustomFormat(id: template.id, name: name, template: newTemplate)
                                },
                                onDelete: {
                                    deleteCustomFormat(id: template.id)
                                }
                            )
                        } label: {
                            Text(template.name)
                        }
                        .padding(.vertical, 2)
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 2)
                    
                    DisclosureGroup {
                        NewTemplateEditorView { name, template in
                            addCustomFormat(name: name, template: template)
                        }
                    } label: {
                        Text("New Format")
                    }
                    .buttonStyle(.plain)
                } label: {
                    HStack{
                        Text("Manage Formats")
                    }
                }
                .buttonStyle(.plain)
                
                DisclosureGroup(){
                    CreditsLegalView(EDR: $EDR)
                        .listRowInsets(EdgeInsets())
                        .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 20))
                } label: {
                    Text("Credits & Legal")
                }
                .buttonStyle(.plain)
            }
            
            Section ("Danger Zone"){
                Button("Super Secret Settings") {
                    // Toggle directly: wrapping a navigationDestination's
                    // isPresented trigger in withAnimation can silently
                    // break the presentation (notably on macOS).
                    isSuperSecretSettingsPresent.toggle()
                }
                .buttonStyle(.plain)
                .compositingGroup()
                
                Button("Reset All Settings") {
                    isAlertPresented.toggle()
                }
                .buttonStyle(.plain)
                .compositingGroup()
            }
            .foregroundStyle(Color.red)
            
            Text("Version \(appVersion)")
        }
    }
}

private struct InlineTemplateEditorView: View {
    let format: CopyFormat
    let onSave: (String, String) -> Void
    let onDelete: () -> Void
    
    @State private var name: String
    @State private var template: String
    
    init(format: CopyFormat, onSave: @escaping (String, String) -> Void, onDelete: @escaping () -> Void) {
        self.format = format
        self.onSave = onSave
        self.onDelete = onDelete
        _name = State(initialValue: format.name)
        _template = State(initialValue: format.template)
    }
    
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }
    
    private var canSave: Bool {
        format.isCustom
            && !trimmedName.isEmpty
            && !template.trimmingCharacters(in: .whitespaces).isEmpty
            && (trimmedName != format.name || template != format.template)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if format.isCustom {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Name")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("My format", text: $name)
                        .textFieldStyle(.plain)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Use {r}, {g} and {b} for the red, green and blue values.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $template)
                        .scrollContentBackground(.hidden)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 80)
                }
                
                HStack {
                    Button("Delete", role: .destructive, action: onDelete)
                    Spacer()
                    Button("Save") {
                        onSave(trimmedName, template)
                    }
                    .disabled(!canSave)
                }
            } else {
                Text(format.template)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                Text("Built-in formats cannot be edited or deleted.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
        .onChange(of: format) { _, newValue in
            name = newValue.name
            template = newValue.template
        }
    }
}

private struct NewTemplateEditorView: View {
    let onAdd: (String, String) -> Void
    
    @State private var name: String = ""
    @State private var template: String = "{r}, {g}, {b}"
    
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }
    
    private var canSave: Bool {
        !trimmedName.isEmpty && !template.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Name")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("My format", text: $name)
                    .textFieldStyle(.plain)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Use {r}, {g} and {b} for the red, green and blue values.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextEditor(text: $template)
                    .scrollContentBackground(.hidden)
                    .font(.system(.body, design: .monospaced))
                    .frame(minHeight: 80)
            }
            
            HStack {
                Spacer()
                Button("Add") {
                    onAdd(trimmedName, template)
                    name = ""
                    template = "{r}, {g}, {b}"
                }
                .disabled(!canSave)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SavedColorsView(r: .constant(1.0), g: .constant(0.8), b: .constant(0.0), EDR: .constant(2.0), isEDR: .constant(false), hasShownEDRInfo: .constant(false), showList: .constant(true))
}
