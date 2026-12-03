//
//  SharedNavbar.swift
//  Finora
//
//  Created by RaZza on 21/09/2026.
//

import SwiftUI

struct SharedNavbar: View {
    var title: String

    var body: some View {
        HStack {
            Text("\(title)")
                .customFont(.poppinsSemiBold, size: .twentyTwo)
                .foregroundStyle(Color.blackPrimary)
            Spacer()
            notificationButton
        }
        .padding(.horizontal, 20)
    }

    private var notificationButton: some View {
        Button {
            // TODO: Navigate to Notification Reminders
        } label: {
            Image("bellIcon")
                .renderingMode(.template)
                .foregroundStyle(Color.blackPrimary)
                .frame(width: 26, height: 34)
        }
        .accessibilityLabel("Notifications")
        .buttonStyle(.glass)
    }
}

#Preview {
    SharedNavbar(title: "Home")
}
