//
//  AppPrimaryButton.swift
//  Finora
//
//  Created by RaZza on 09/08/2026.
//

import SwiftUI


struct AppPrimaryButton: View {
    var title: String
    var textColor: Color
    var backgroundColor: Color
    var action: () -> Void
    
    var body: some View {
        VStack {
            Button {
                action()
            } label: {
                Text(title)
                    .foregroundStyle(textColor)
                    .customFont(.poppinsMedium, size: .eighteen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(backgroundColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.horizontal, 20)
            }
            .buttonStyle(.plain)
            
        }
    }
}

#Preview {
    AppPrimaryButton(title: "Button", textColor: Color.whitePrimary, backgroundColor: Color.blackPrimary, action: {})
}
