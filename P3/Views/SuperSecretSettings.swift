//
//  SuperSecretSettings.swift
//  P3
//
//  Created by Hubert  Greszta on 19/12/2026.
//

import SwiftUI


struct SuperSecretSettings: View {
    
    @Binding var EDR: Double
    
    var body: some View {
        VStack() {
            VStack(alignment: .center) {
                Text("Super Secret Settings!")
                    .font(.system(size: 32, weight: .bold))
                Text("ONLY EDIT IF YOU KNOW WHAT YOU ARE DOING!")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(8)
                
                Button() {
                    EDR = 2.0
                } label: {
                    Text("Reset to default")
                        .font(.title)
                        .bold()
                        .foregroundStyle(Color.red)
                }
                Text("and save me from the horrors i just made")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.secondary)
            }
            
            Divider()
            
            List {
                
                // EDR value
                HStack {
                    Text("Max EDR value:")
                    
                    TextField(
                        "value",
                        value: $EDR,
                        format: .number.precision(.fractionLength(1))
                    )
                    .textFieldStyle(.plain)
                    .monospaced()
                    .multilineTextAlignment(.trailing)
                }
                
            }
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    SuperSecretSettings(EDR: .constant(2.0))
}
