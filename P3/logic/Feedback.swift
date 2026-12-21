//
//  Feedback.swift
//  P3
//
//  Created by Hubert  Greszta on 21/12/2026.
//

import Foundation
import Darwin
#if canImport(MessageUI)
import MessageUI
#endif

/// Collects the data that goes into the "Share Feedback" email: system
/// information plus the app's log file, written to a single report file
/// that the mail composer attaches.
enum Feedback {

    /// Where feedback emails are sent (same address as the Email link).
    static let recipientEmail = "hubert@poke.com"

    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }

    static var appVersion: String {
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
        return "\(shortVersion) (\(build))"
    }

    /// Hardware description: the device model on iOS/visionOS, the Mac model
    /// on macOS.
    static var deviceModel: String {
        #if os(macOS)
        var model = [CChar](repeating: 0, count: 256)
        var size = model.count
        if sysctlbyname("hw.model", &model, &size, nil, 0) == 0 {
            let bytes = model.prefix(while: { $0 != 0 }).map { UInt8(bitPattern: $0) }
            if let string = String(bytes: bytes, encoding: .ascii) {
                return string
            }
        }
        #endif
        var uts = utsname()
        uname(&uts)
        return withUnsafePointer(to: &uts.machine) { pointer in
            pointer.withMemoryRebound(to: CChar.self, capacity: 1) { cString in
                String(cString: cString)
            }
        }
    }

    /// Key/value system information included at the top of the report.
    static var systemInfo: String {
        let process = ProcessInfo.processInfo
        var lines: [String] = []
        lines.append("App version: \(appVersion)")
        lines.append("Device: \(deviceModel)")
        lines.append("OS: \(process.operatingSystemVersionString)")
        lines.append("Locale: \(Locale.current.identifier)")
        lines.append(
            "Memory: \(ByteCountFormatter.string(fromByteCount: Int64(process.physicalMemory), countStyle: .memory))"
        )
        if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
           let free = attrs[.systemFreeSize] as? Int64 {
            lines.append(
                "Disk free: \(ByteCountFormatter.string(fromByteCount: free, countStyle: .file))"
            )
        }
        lines.append("Generated: \(Date())")
        return lines.joined(separator: "\n")
    }

    /// Writes the report (system info + app log) to a temporary file and
    /// returns its URL so it can be attached to the feedback email.
    static func prepareReport() throws -> URL {
        AppLogger.shared.log("Feedback report requested")

        var contents = "P3 feedback report\n==================\n\n"
        contents += "System information:\n\(systemInfo)\n\n"
        contents += "App log:\n"
        if let log = try? String(contentsOf: AppLogger.shared.logFileURL, encoding: .utf8),
           !log.isEmpty {
            contents += log
        } else {
            contents += "(no log entries)\n"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("P3-feedback-\(formatter.string(from: Date())).txt")
        try contents.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    static var emailSubject: String {
        "P3 feedback — v\(shortVersion)"
    }

    static var emailBody: String {
        """
        Hi Hubert,

        Here's some feedback about P3:

        (write your feedback here)

        —
        Sent from the P3 app. The attached report contains system
        information and recent app logs to help with debugging.
        """
    }

    /// `mailto:` fallback used when no mail account is set up.
    /// Carries the prefilled subject/body but cannot attach the report.
    static var mailtoURL: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipientEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: emailSubject),
            URLQueryItem(name: "body", value: emailBody),
        ]
        return components.url
    }

    /// Whether a native mail composer is available on this device.
    /// macOS has no composer API — the share sheet is used there instead —
    /// so this is always true off iOS.
    static var canSendMail: Bool {
        #if os(iOS) || os(visionOS)
        return MFMailComposeViewController.canSendMail()
        #else
        return true
        #endif
    }
}