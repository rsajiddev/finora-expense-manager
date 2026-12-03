//
//  InitialSetupView.swift
//  Divvy
//
//  Created by RaZza on 08/08/2026.
//

import SwiftUI

struct InitialSetupView: View {
    @Environment(\.theme) private var theme
    @State private var name = ""
    @State private var currency = ""
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, currency
    }

    private var isContinueEnabled: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !currency.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("👋")
                .font(.system(size: 34))
                .padding(.bottom, 14)

            Text("Welcome to Divvy")
                .customFont(.poppinsBold, size: .twentySeven)
                .foregroundStyle(theme.textSeondaryColor)

            Text("What should we call you?")
                .customFont(.poppinsRegular, size: .fourteen)
                .foregroundStyle(theme.textSeondaryColor.opacity(0.6))
                .padding(.top, 6)
                .padding(.bottom, 30)

            field(title: "Your Name", placeholder: "Enter your name", text: $name, focus: .name)
                .padding(.bottom, 22)

            field(title: "Your Currency", placeholder: "Enter your currency", text: $currency, focus: .currency)

            Spacer(minLength: 30)

            continueButton
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 24)
        .background(theme.screenBackground)
    }

    // MARK: Reusable Field
    @ViewBuilder
    private func field(title: String, placeholder: String, text: Binding<String>, focus: Field) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .customFont(.poppinsSemiBold, size: .twelve)
                .foregroundStyle(theme.textSeondaryColor)

            TextField(placeholder, text: text)
                .customFont(.poppinsRegular, size: .fifteen)
                .focused($focusedField, equals: focus)
                .padding(16)
                .background(theme.textTertiaryColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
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
        .foregroundStyle(theme.textPrimaryColor)
        .background(theme.textSeondaryColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .opacity(isContinueEnabled ? 1 : 0.32)
        .disabled(!isContinueEnabled)
    }

    private func saveAndContinue() {
        UserDefaultsManager.shared.currentUser = UserProfile(
            name: name.trimmingCharacters(in: .whitespaces),
            currency: currency.trimmingCharacters(in: .whitespaces)
        )
        UserDefaultsManager.shared.isOnboarding = true
    }
}

#Preview {
    InitialSetupView()
        .themeAware()
}
