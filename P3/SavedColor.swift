//
//  Reminder.swift
//  P3
//
//  Created by Hubert  Greszta on 04/11/2026.
//


import Foundation
import SwiftData

@Model
final class Reminder {
    var name: String
    var isCompleted = false
    
    init(name: String, isCompleted: Bool = false) {
        self.name = name
        self.isCompleted = isCompleted
    }
}
