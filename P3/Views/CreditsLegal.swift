//
//  CreditsLegalView.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI

struct CreditsLegalView: View {
    
    var deviceModel: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        return machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
    }
    #if os(iOS)
    var diagnosticsStringiOS: String {
        """
        
        --- Device Info ---
        App: p3 \(appVersion)
        OS: \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)
        Model: \(deviceModel)
        """
    }
    #endif
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }
    
    var Subject: String {
        "P3 Feedback \(appVersion)"
    }
    
    func feedbackURL() -> URL? {
        let Subject = Subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        #if os(iOS)
        let body = diagnosticsStringiOS.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        #else
        let body = ""
        #endif
        return URL(string: "mailto:hubert@poke.com?subject=\(Subject)&body=\(body)")
    }
    
    
    @State private var showShakeSheet = false
    @Binding var EDR: Double
    @Environment(\.openURL) private var openURL
    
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
            
            Button() {
                guard let url = feedbackURL() else { return }
                
                openURL(url)
                
                print(url)
            } label: {
                Text("Share Feedback")
                Image(systemName: "exclamationmark.bubble")
            }
            
            Text("Version \(appVersion)")
                
        }
        .onShake {
            showShakeSheet = true
        }
        .sheet(isPresented: $showShakeSheet) {
            SuperSecretSettingsView(EDR: $EDR)
        }
    }
}
