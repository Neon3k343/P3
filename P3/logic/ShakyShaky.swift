//
//  ShakyShaky.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI

// 1. Define a custom notification name
extension NSNotification.Name {
    static let deviceDidShake = NSNotification.Name("deviceDidShake")
}

// 2. Override motionEnded on UIWindow to post the notification
// (UIKit-only; device shake doesn't exist on macOS)
#if canImport(UIKit)
import UIKit

extension UIWindow {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .deviceDidShake, object: nil)
        }
    }
}
#endif

// 3. Create a ViewModifier to listen for the notification
struct DeviceShakeViewModifier: ViewModifier {
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
                action()
            }
    }
}

// 4. Add a clean View extension for easy use
extension View {
    func onShake(perform action: @escaping () -> Void) -> some View {
        self.modifier(DeviceShakeViewModifier(action: action))
    }
}