//
//  Settings.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import Foundation
import Combine

// MARK: - Settings

/// Reads and resets every super-secret setting straight from UserDefaults,
/// without needing any view (and therefore any `@Binding`) in the loop.
enum Settings {

    /// Keys whose value differing from the factory default counts as
    /// "settings have been changed".
    ///
    /// `edrInfoShown` is intentionally NOT tracked: it flips to `true`
    /// during normal use (first time EDR is enabled) and would otherwise
    /// keep the reset button on screen forever.
    private static let trackedDoubleKeys: [(String, Double)] = [
        (SettingsKey.maxEDR, SettingsDefaults.maxEDR),
        (SettingsKey.sliderDeadzone, SettingsDefaults.sliderDeadzone),
        (SettingsKey.fullscreenAnimDuration, SettingsDefaults.fullscreenAnimDuration),
        (SettingsKey.edrAnimDuration, SettingsDefaults.edrAnimDuration),
        (SettingsKey.contrastingAnimDuration, SettingsDefaults.contrastingAnimDuration),
        (SettingsKey.expandAnimDuration, SettingsDefaults.expandAnimDuration),
        (SettingsKey.saveFeedbackDelay, SettingsDefaults.saveFeedbackDelay),
        (SettingsKey.saveSpringResponse, SettingsDefaults.saveSpringResponse),
        (SettingsKey.saveSpringDamping, SettingsDefaults.saveSpringDamping),
        (SettingsKey.saveFadeDuration, SettingsDefaults.saveFadeDuration),
    ]

    /// `true` when any tracked setting differs from its factory default.
    static var isModified: Bool {
        let defaults = UserDefaults.standard

        for (key, defaultValue) in trackedDoubleKeys {
            if let current = defaults.object(forKey: key) as? Double,
               current != defaultValue {
                return true
            }
        }

        if let precision = defaults.object(forKey: SettingsKey.fieldPrecision) as? Int,
           precision != SettingsDefaults.fieldPrecision {
            return true
        }

        return false
    }

    /// Restores every super-secret setting to its factory default.
    static func resetAll() {
        let defaults = UserDefaults.standard

        for (key, defaultValue) in trackedDoubleKeys {
            defaults.set(defaultValue, forKey: key)
        }
        defaults.set(SettingsDefaults.fieldPrecision, forKey: SettingsKey.fieldPrecision)
        defaults.set(SettingsDefaults.edrInfoShown, forKey: SettingsKey.edrInfoShown)
    }
}

// MARK: - SettingsMonitor

/// Publishes `isModified` and keeps it up to date no matter which view
/// (or `SuperSecretSettings`) writes the setting.
final class SettingsMonitor: ObservableObject {
    @Published private(set) var isModified: Bool = Settings.isModified

    private var observer: NSObjectProtocol?

    init() {
        observer = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: UserDefaults.standard,
            queue: .main
        ) { [weak self] _ in
            let modified = Settings.isModified
            guard self?.isModified != modified else { return }
            self?.isModified = modified
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}