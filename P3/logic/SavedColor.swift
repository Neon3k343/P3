//
//  Reminder.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//


import Foundation
import SwiftData

@Model
final class SavedColor {
    var id = UUID()
    var red: Double
    var green: Double
    var blue: Double
    var note: String
    var createdAt: Date = Date()
    init(red: Double, green: Double, blue: Double, note: String) {
        self.red = red
        self.green = green
        self.blue = blue
        self.note = note
    }
}
