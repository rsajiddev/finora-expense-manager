//
//  InitialSetupView.swift
//  Divvy
//
//  Created by RaZza on 08/08/2026.
//

import SwiftUI


struct InitialSetupView: View {
    @State private var name = ""
    @State private var currency = ""
    var onContinue: () -> Void

    private var isContinueEnabled: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !currency.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ZStack {
            Color.whitePrimary.ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    headerSection
                    
                    textFieldArea(title: "Your Name", placeholder: "Enter your name", text: $name)
                        .padding(.bottom, 22)
                    
                    textFieldArea(title: "Your Currency", placeholder: "Enter your currency", text: $currency)

                 
                }
                .padding(.horizontal, 26)
                .padding(.vertical, 24)
            }
            
            VStack {
                Spacer()
                continueButton
                  
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("👋")
                .font(.system(size: 34))
                .padding(.bottom, 14)
            
            Text("Welcome to Divvy")
                .customFont(.poppinsBold, size: .twentySeven)
                .foregroundStyle(Color.blackPrimary)
            
            Text("What should we call you?")
                .customFont(.poppinsRegular, size: .fourteen)
                .foregroundStyle(Color.blackPrimary.opacity(0.5))
                .padding(.top, 6)
                .padding(.bottom, 30)
        }
    }
    
    
    private func textFieldArea(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(Color.blackPrimary)

            TextField("", text: text, prompt: Text(placeholder))
                .customFont(.poppinsRegular, size: .sixteen)
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14))
                .tint(Color.blackPrimary)
        }
    }

    // MARK: Continue Button
    private var continueButton: some View {
        Button(action: saveAndContinue) {
            Text("Continue")
                .customFont(.poppinsBold, size: .fifteen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
        }
        .foregroundStyle(Color.whitePrimary)
        .background(Color.blackPrimary, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 20)
        .opacity(isContinueEnabled ? 1 : 0.32)
        .disabled(!isContinueEnabled)
        .buttonStyle(.plain)
    }

    private func saveAndContinue() {
        
//        UserDefaultsManager.shared.currentUser = UserProfile(
//            name: name.trimmingCharacters(in: .whitespaces),
//            currency: currency.trimmingCharacters(in: .whitespaces)
//        )
//        UserDefaultsManager.shared.isOnboarding = true
        
        onContinue()
    }
}

#Preview {
    InitialSetupView(onContinue: {})
}
    
