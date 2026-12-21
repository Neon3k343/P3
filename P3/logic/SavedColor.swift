//
//  SavedColor.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//

import Foundation
import SwiftData

@Model
final class SavedColor {
    var id = UUID()
    var red: Double = 0.0
    var green: Double = 0.0
    var blue: Double = 0.0
    var note: String = ""
    var createdAt: Date = Date.now
    var isFavorite: Bool = false

    init(
        red: Double,
        green: Double,
        blue: Double,
        note: String,
        createdAt: Date = .now,
        isFavorite: Bool = false
    ) {
        self.red = red
        self.green = green
        self.blue = blue
        self.note = note
        self.createdAt = createdAt
        self.isFavorite = isFavorite
        
    }
}
