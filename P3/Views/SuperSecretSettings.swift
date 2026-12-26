//
//  SuperSecretSettings.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI


struct SuperSecretSettingsView: View {

    @Binding var EDR: Double

    // Every setting is read/written straight from UserDefaults via its key.
    // No bindings are threaded through the view tree — the consumer views
    // observe the same keys and update live.
    @AppStorage(SettingsKey.edrInfoShown) private var edrInfoShown: Bool = SettingsDefaults.edrInfoShown

    @AppStorage(SettingsKey.sliderDeadzone) private var sliderDeadzone: Double = SettingsDefaults.sliderDeadzone
    @AppStorage(SettingsKey.fieldPrecision) private var fieldPrecision: Int = SettingsDefaults.fieldPrecision

    @AppStorage(SettingsKey.fullscreenAnimDuration) private var fullscreenAnimDuration: Double = SettingsDefaults.fullscreenAnimDuration
    @AppStorage(SettingsKey.edrAnimDuration) private var edrAnimDuration: Double = SettingsDefaults.edrAnimDuration
    @AppStorage(SettingsKey.contrastingAnimDuration) private var contrastingAnimDuration: Double = SettingsDefaults.contrastingAnimDuration
    @AppStorage(SettingsKey.expandAnimDuration) private var expandAnimDuration: Double = SettingsDefaults.expandAnimDuration
    @AppStorage(SettingsKey.saveFeedbackDelay) private var saveFeedbackDelay: Double = SettingsDefaults.saveFeedbackDelay
    @AppStorage(SettingsKey.saveSpringResponse) private var saveSpringResponse: Double = SettingsDefaults.saveSpringResponse
    @AppStorage(SettingsKey.saveSpringDamping) private var saveSpringDamping: Double = SettingsDefaults.saveSpringDamping
    @AppStorage(SettingsKey.saveFadeDuration) private var saveFadeDuration: Double = SettingsDefaults.saveFadeDuration

    /// Clamp EDR so a stray keystroke can't wedge the app (e.g. 0.0 or 999).
    private var clampedEDR: Binding<Double> {
        Binding(
            get: { EDR },
            set: { EDR = min(max($0, 0.5), 10.0) }
        )
    }

    func resetToDefaults() {
        // Shared with the on-screen rescue button in TopControlBar
        Settings.resetAll()
    }

    var body: some View {
        VStack() {
            VStack(alignment: .center) {
                Text("Super Secret Settings!")
                    .font(.system(size: 32, weight: .bold))
                Text("ONLY EDIT IF YOU KNOW WHAT YOU ARE DOING!")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(8)

                Button() {
                    resetToDefaults()
                } label: {
                    Text("Reset to default")
                        .font(.title)
                        .bold()
                        .foregroundStyle(Color.red)
                }
                Text("and save me from the horrors i just made")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.secondary)
            }

            Divider()

            List {

                // MARK: EDR

                Section("EDR") {
                    HStack {
                        Text("Max EDR value:")

                        TextField(
                            "value",
                            value: clampedEDR,
                            format: .number.precision(.fractionLength(1))
                        )
                        .textFieldStyle(.plain)
                        .monospaced()
                        .multilineTextAlignment(.trailing)
                    }

                    Toggle("EDR explainer shown", isOn: $edrInfoShown)
                }

                // MARK: Sliders & input

                Section("Sliders & input") {
                    DoubleSettingRow(title:
                        "Slider deadzone:",
                        value: $sliderDeadzone,
                        fractionLength: 4
                    )
                    IntSettingRow(title:
                        "Text field precision:",
                        value: $fieldPrecision,
                        range: 0...8
                    )
                }

                // MARK: Animations

                Section("Animations") {
                    DoubleSettingRow(title:
                        "Fullscreen toggle (s):",
                        value: $fullscreenAnimDuration
                    )
                    DoubleSettingRow(title:
                        "EDR toggle (s):",
                        value: $edrAnimDuration
                    )
                    DoubleSettingRow(title:
                        "Contrasting style (s):",
                        value: $contrastingAnimDuration
                    )
                    DoubleSettingRow(title:
                        "Note expand (s):",
                        value: $expandAnimDuration
                    )
                    DoubleSettingRow(title:
                        "Save feedback delay (s):",
                        value: $saveFeedbackDelay
                    )
                    DoubleSettingRow(title:
                        "Save spring response:",
                        value: $saveSpringResponse
                    )
                    DoubleSettingRow(title:
                        "Save spring damping:",
                        value: $saveSpringDamping
                    )
                    DoubleSettingRow(title:
                        "Save fade-out (s):",
                        value: $saveFadeDuration
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Setting rows

/// A labelled text field for a Double setting.
private struct DoubleSettingRow: View {
    let title: String
    @Binding var value: Double
    var fractionLength: Int = 2

    var body: some View {
        HStack {
            Text(title)

            Spacer()
            
            TextField(
                "value",
                value: $value,
                format: .number.precision(.fractionLength(fractionLength))
            )
            .textFieldStyle(.plain)
            .monospaced()
            .frame(width: 80)
            .multilineTextAlignment(.trailing)
        }
    }
}

/// A labelled stepper for an Int setting.
private struct IntSettingRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack {
            Text(title)

            Spacer()

            Text("\(value)")
                .monospaced()

            Stepper("", value: $value, in: range)
                .labelsHidden()
        }
    }
}

#Preview {
    SuperSecretSettingsView(EDR: .constant(2.0))
}
