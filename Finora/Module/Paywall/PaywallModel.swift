//
//  PaywallModel.swift
//  Finora
//
//  Created by RaZza on 10/08/2026.
//

import Foundation


struct PaywallPlan: Equatable {
    let id: String
    let title: String
    let subtitle: String
    let price: String
    let badge: String?

    static let weekly = PaywallPlan(
        id: "com.premium.weekly",
        title: "Weekly",
        subtitle: "Billed every week",
        price: "$3.99",
        badge: nil
    )
    static let monthly = PaywallPlan(
        id: "com.premium.monthly",
        title: "Monthly",
        subtitle: "Billed every month",
        price: "$9.99",
        badge: nil
    )
    static let annual = PaywallPlan(
        id: "com.premium.yearly",
        title: "Annual Plan",
        subtitle: "Just $4.16/mo · billed annually",
        price: "$49.99",
        badge: "Save 40%"
    )

  
}

// MARK:  Feature
struct PremiumFeature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String

    static let defaultFeatures: [PremiumFeature] = [
        PremiumFeature(
            icon: "paintpalette.fill",
            title: "Custom Theme Colors",
            subtitle:
                "Personalize Finora's accent color and cards to match your style."
        ),
        PremiumFeature(
            icon: "bell.badge.fill",
            title: "Monthly Receipt Reminders",
            subtitle: "Get nudged to review and file your receipts every month."
        ),
        PremiumFeature(
            icon: "faceid",
            title: "App Lock with Face ID",
            subtitle:
                "Keep your balance and history private, even if your phone isn't."
        ),
        PremiumFeature(
            icon: "person.3.fill",
            title: "Unlimited Split Groups",
            subtitle:
                "Create as many shared expense groups as you need, with no cap."
        ),
        PremiumFeature(
            icon: "square.and.arrow.up.on.square.fill",
            title: "Export Reports",
            subtitle:
                "Download clean PDF & CSV records of your spending anytime."
        ),
    ]
}
