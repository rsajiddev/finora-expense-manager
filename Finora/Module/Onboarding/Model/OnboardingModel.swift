//
//  OnboardingModel.swift
//  Finora
//
//  Created by RaZza on 19/07/2026.
//

import Foundation

struct OnboardingModel: Identifiable, Hashable {
    let id = UUID()

    let image: String
    let title: String
    let subtitle: String
}

extension OnboardingModel {

    static let pages: [OnboardingModel] = [

        OnboardingModel(
            image: "onboarding1",
            title: "Smart Expense\nTracker",
            subtitle: "Log purchases in seconds, categorize spending, and keep your budget on track—without the hassle."
        ),

        OnboardingModel(
            image: "onboarding2",
            title: "Bill Splitter\nMade Simple",
            subtitle: "Split costs fairly with friends, track who owes what, and settle up in just a few taps."
        ),

        OnboardingModel(
            image: "onboarding3",
            title: "Insights &\nStatistics",
            subtitle: "See trends over time with clear charts, summaries, and insights that help you spend smarter."
        )
    ]
}
