//
//  SettingsKey.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import Foundation

/// UserDefaults keys for every adjustable setting in the app.
///
/// Views declare the settings they use directly with
/// `@AppStorage(SettingsKey.someKey)`. Because the store is keyed by string,
/// no `@Binding` has to be threaded through the view hierarchy — a change
/// made in `SuperSecretSettings` is instantly reflected everywhere that
/// observes the same key.
enum SettingsKey {
    // MARK: Accent color
    static let accentR = "accent_r"
    static let accentG = "accent_g"
    static let accentB = "accent_b"

    // MARK: EDR
    static let maxEDR = "max_EDR"
    static let edrInfoShown = "edrInfoShown"

    // MARK: Sliders & input
    static let sliderDeadzone = "sliderDeadzone"
    static let fieldPrecision = "fieldPrecision"

    // MARK: Animations
    static let fullscreenAnimDuration = "fullscreenAnimDuration"
    static let edrAnimDuration = "edrAnimDuration"
    static let contrastingAnimDuration = "contrastingAnimDuration"
    static let expandAnimDuration = "expandAnimDuration"
    static let saveFeedbackDelay = "saveFeedbackDelay"
    static let saveSpringResponse = "saveSpringResponse"
    static let saveSpringDamping = "saveSpringDamping"
    static let saveFadeDuration = "saveFadeDuration"

    // MARK: Copy formats
    /// JSON-encoded `[CopyFormat]` of user-defined custom copy formats
    static let customCopyFormats = "customCopyFormats"
}

/// Factory-default value for every setting.
enum SettingsDefaults {
    static let accentR: Double = 1.0
    static let accentG: Double = 0.8
    static let accentB: Double = 0.0
    static let maxEDR: Double = 2.0
    static let edrInfoShown: Bool = false

    static let sliderDeadzone: Double = 0.0001
    static let fieldPrecision: Int = 3

    static let fullscreenAnimDuration: Double = 0.25
    static let edrAnimDuration: Double = 0.3
    static let contrastingAnimDuration: Double = 0.25
    static let expandAnimDuration: Double = 0.2
    static let saveFeedbackDelay: Double = 0.6
    static let saveSpringResponse: Double = 0.15
    static let saveSpringDamping: Double = 0.7
    static let saveFadeDuration: Double = 0.15
}