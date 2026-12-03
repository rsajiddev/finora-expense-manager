//
//  OnboardingObservable.swift
//  Finora
//
//  Created by RaZza on 04/08/2026.
//

import Foundation

@MainActor
@Observable
final class OnboardingObservable {

    let pages = OnboardingModel.pages
    var currentIndex = 0

    var totalPages: Int { pages.count }
    var isLastPage: Bool { currentIndex == pages.count - 1 }
    var currentPage: OnboardingModel { pages[currentIndex] }

    func nextPage() {
        guard currentIndex < pages.count - 1 else { return }
        currentIndex += 1
    }

//    func previousPage() {
//        guard currentIndex > 0 else { return }
//        currentIndex -= 1
//    }
}
