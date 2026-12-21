//
//  AppLogger.swift
//  P3
//
//  Created by Hubert  Greszta on 21/12/2026.
//

import Foundation

/// Tiny append-only file logger.
///
/// Writes timestamped lines to a file in the app's Caches directory so the
/// contents can be collected and attached to an email when sharing feedback.
/// Call `AppLogger.shared.log("...")` anywhere to record an event.
final class AppLogger {

    static let shared = AppLogger()

    /// Where log lines are written.
    let logFileURL: URL

    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter
    }()

    private init() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        logFileURL = caches.appendingPathComponent("P3.log", isDirectory: false)
    }

    /// Append a single timestamped line to the log file.
    func log(_ message: String) {
        let line = "\(Self.timestampFormatter.string(from: Date())) \(message)\n"
        guard let data = line.data(using: .utf8) else { return }

        if let handle = try? FileHandle(forWritingTo: logFileURL) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: logFileURL)
        }
    }
}