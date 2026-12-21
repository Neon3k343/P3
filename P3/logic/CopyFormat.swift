//
//  CopyFormat.swift
//  P3
//
//  Created by Hubert Greszta on 21/12/2026.
//

import Foundation

/// A format used when copying a color's values.
///
/// A format is just a name plus a template string. The placeholders
/// `{r}`, `{g}` and `{b}` are replaced with the color's red, green and
/// blue component values (formatted to 3 decimal places) when the
/// color is copied.
struct CopyFormat: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var template: String

    /// True if this format was saved by the user (as opposed to being built in).
    var isCustom: Bool { !id.hasPrefix("builtin.") }

    /// All placeholder names the template can use.
    static let placeholders = ["{r}", "{g}", "{b}"]

    /// Returns the template with placeholders replaced by the given values.
    func rendered(red: Double, green: Double, blue: Double) -> String {
        template
            .replacingOccurrences(of: "{r}", with: String(format: "%.3f", red))
            .replacingOccurrences(of: "{g}", with: String(format: "%.3f", green))
            .replacingOccurrences(of: "{b}", with: String(format: "%.3f", blue))
    }
}

extension CopyFormat {
    static let swiftUI = CopyFormat(
        id: "builtin.swiftUI",
        name: "SwiftUI",
        template: "Color(.displayP3, red: {r}, green: {g}, blue: {b})"
    )

    static let css = CopyFormat(
        id: "builtin.css",
        name: "CSS",
        template: "color(display-p3 {r} {g} {b})"
    )

    static let colorsetJSON = CopyFormat(
        id: "builtin.colorsetJSON",
        name: ".colorset JSON",
        template:
        """
        {
          "colors" : [
            {
              "color" : {
                "color-space" : "display-p3",
                "components" : {
                  "alpha" : "1.000",
                  "blue" : "{b}",
                  "green" : "{g}",
                  "red" : "{r}"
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
        """
    )

    /// The special row in the picker that opens the format editor.
    static let custom = CopyFormat(id: "custom", name: "Custom", template: "")

    /// The formats shown in the picker, not counting the "Custom" editor option
    static var builtIn: [CopyFormat] { [.swiftUI, .css, .colorsetJSON] }
}