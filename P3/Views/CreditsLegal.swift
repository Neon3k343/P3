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
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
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
                .padding()
            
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
                        VStack {
                            HStack{
                                HStack{
                                    Spacer()
                                    Image(systemName: link.iconName)
                                    Spacer()
                                }
                                .frame(width: 12, height: 12, alignment: .center)
                                Text(link.title)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            if let subtitle = link.subtitle {
                                Text(subtitle)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            
                            Divider()
                        }
                    }
                    .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            Button() {
                guard let url = feedbackURL() else { return }
                
                openURL(url)
                
                print(url)
            } label: {
                HStack{
                    Text("Share Feedback")
                    Image(systemName: "exclamationmark.bubble")
                }
                .padding()
            }
                .buttonStyle(.plain)
                .padding(.bottom)
                
        }
        .onShake {
            showShakeSheet = true
        }
        .sheet(isPresented: $showShakeSheet) {
            SuperSecretSettingsView(EDR: $EDR)
        }
    }
}
