//
//  CreditsLegalView.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI

struct CreditsLegalView: View {
    
    @State private var showShakeSheet = false
    @Binding var EDR: Double

    @State private var showFeedbackSheet = false
    @State private var feedbackReportURL: URL?
    @State private var feedbackError: String?
    
    var body: some View {
        VStack() {
            Spacer()
            
            Bundle.main.appIcon
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
                .padding(.bottom, 16)
            
            Text("Created by")
                .font(.title2)
            Text("Hubert Greszta")
                .font(.title)
                .bold()
                .foregroundColor(.primary)
            Text("Copyright © 2026")
                .font(Font.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.bottom, 16)
            
            ForEach(Links.all) { link in
                if let url = link.url {
                    Link(destination: url) {
                        HStack {
                            Label(link.title, systemImage: link.iconName)
                            Spacer()
                            if let subtitle = link.subtitle {
                                Text(subtitle)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.bottom, 8)
                    }
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button {
                do {
                    feedbackReportURL = try Feedback.prepareReport()
                    showFeedbackSheet = true
                } catch {
                    feedbackError = "Couldn't collect the feedback report: \(error.localizedDescription)"
                }
            } label: {
                Text("Share Feedback")
                Image(systemName: "exclamationmark.bubble")
            }
            Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")")
                .safeAreaPadding()
        }
        .onShake {
            showShakeSheet = true
        }
        .sheet(isPresented: $showShakeSheet) {
            SuperSecretSettings(EDR: $EDR)
        }
        .sheet(isPresented: $showFeedbackSheet) {
            if let reportURL = feedbackReportURL {
                FeedbackSheet(reportURL: reportURL) {
                    showFeedbackSheet = false
                    feedbackReportURL = nil
                }
            }
        }
        .alert("Feedback", isPresented: Binding(
            get: { feedbackError != nil },
            set: { if !$0 { feedbackError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(feedbackError ?? "")
        }
    }
}
