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
    
    var body: some View {
        VStack() {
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
        }
        .onShake {
            showShakeSheet = true
        }
        .sheet(isPresented: $showShakeSheet) {
            SuperSecretSettings(EDR: $EDR)
        }
    }
}
