//
//  FeedbackSheet.swift
//  P3
//
//  Created by Hubert  Greszta on 21/12/2026.
//

import SwiftUI
#if !os(macOS)
import UIKit
#if canImport(MessageUI)
import MessageUI
#endif
#endif

/// The sheet shown from the "Share Feedback" button.
///
/// - iOS/visionOS: presents `MFMailComposeViewController` with the feedback
///   report attached and the recipient/subject/body prefilled.
/// - macOS: there is no mail composer API, so it triggers the system Mail
///   sharing service directly with the same report attached and prefilled.
/// - Fallback (no mail account): a plain `mailto:` link with the prefilled
///   subject/body, without the attachment.
struct FeedbackSheet: View {

    let reportURL: URL
    let onDismiss: () -> Void

    var body: some View {
        Group {
            if Feedback.canSendMail {
                composer
            } else {
                FeedbackNoMailView(onDismiss: onDismiss)
            }
        }
        .frame(minWidth: 360, minHeight: 320)
    }

    @ViewBuilder
    private var composer: some View {
        #if os(macOS)
        FeedbackShareOverlay(reportURL: reportURL, onDone: onDismiss)
        #else
        FeedbackMailComposer(reportURL: reportURL, onDone: onDismiss)
        #endif
    }
}

// MARK: - iOS / visionOS composer

#if !os(macOS)

/// Wraps `MFMailComposeViewController` as the sheet content.
private struct FeedbackMailComposer: UIViewControllerRepresentable {

    let reportURL: URL
    let onDone: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onDone: onDone)
    }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()
        controller.mailComposeDelegate = context.coordinator
        controller.setToRecipients([Feedback.recipientEmail])
        controller.setSubject(Feedback.emailSubject)
        controller.setMessageBody(Feedback.emailBody, isHTML: false)
        if let data = try? Data(contentsOf: reportURL) {
            controller.addAttachmentData(
                data,
                mimeType: "text/plain",
                fileName: reportURL.lastPathComponent
            )
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onDone: () -> Void

        init(onDone: @escaping () -> Void) {
            self.onDone = onDone
        }

        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            // Closing the SwiftUI sheet dismisses the composer.
            onDone()
        }
    }
}

#endif

// MARK: - macOS share overlay

#if os(macOS)

import AppKit

/// macOS has no mail composer API, so this triggers the system Mail sharing
/// service directly with the report attached and prefilled. If the Mail
/// service is unavailable it falls back to a generic share picker, and then
/// to a plain `mailto:` link.
private struct FeedbackShareOverlay: NSViewRepresentable {

    let reportURL: URL
    let onDone: () -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()

        DispatchQueue.main.async {
            let items: [Any] = [reportURL]

            // NB: sharingServices(forItems:) is deprecated since macOS 13, but
            // it's still the only way to grab the raw service and set its
            // subject/recipients before sharing.
            let services = NSSharingService.sharingServices(forItems: items)
            if let mail = services.first(where: { $0.title.lowercased().contains("mail") }) {
                mail.subject = Feedback.emailSubject
                mail.recipients = [Feedback.recipientEmail]
                mail.perform(withItems: items)
            } else if services.isEmpty, let url = Feedback.mailtoURL {
                NSWorkspace.shared.open(url)
            } else {
                NSSharingServicePicker(items: items)
                    .show(relativeTo: .zero, of: view, preferredEdge: .maxY)
            }

            onDone()
        }

        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

#endif

// MARK: - No-mail fallback

/// Shown when no mail account is set up on the device.
private struct FeedbackNoMailView: View {

    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "envelope.open")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)

            Text("No mail account is set up on this device, so the feedback report can't be attached to an email.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            if let url = Feedback.mailtoURL {
                Link(destination: url) {
                    Label("Open mail anyway (no attachment)", systemImage: "envelope")
                }
            }

            Button("Close", action: onDismiss)
                .keyboardShortcut(.defaultAction)
        }
        .padding()
    }
}