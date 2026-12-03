//
//  OnboardingScreen.swift
//  Finora
//
//  Created by RaZza on 19/07/2026.
//

import SwiftUI

struct OnboardingScreen: View {
    @State private var viewModel = OnboardingObservable()
    var onConitune: () -> Void

    var body: some View {

        ZStack {
            VStack {
                TabView(selection: $viewModel.currentIndex) {
                    ForEach(Array(viewModel.pages.enumerated()), id: \.offset) { index, page in
                        onboardingPage(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                pageIndicator
                    .padding(.top, 20)
                    .padding(.bottom, 12)
    
                AppPrimaryButton(title: viewModel.currentIndex == viewModel.totalPages - 1 ? "Continue" : "Next", textColor: Color.whitePrimary, backgroundColor: Color.blackPrimary) {

                    if viewModel.isLastPage {
                        onConitune()
                    } else {
                        withAnimation(.easeInOut) {
                            viewModel.nextPage()
                        }
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func onboardingPage(page: OnboardingModel) -> some View {
        ZStack {
            
            Color.whitePrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                Spacer()
                
                Image(page.image)
                    .resizable()
                    .scaledToFit()
                
                Spacer()
                
                VStack(spacing: 12) {
                    
                    Text(page.title)
                        .foregroundStyle(Color.blackPrimary)
                        .customFont(.poppinsMedium, size: .twentyFive)
                        .multilineTextAlignment(.center)
                    
                    Text(page.subtitle)
                        .foregroundStyle(Color.blackPrimary)
                        .customFont(.poppinsRegular, size: .fourteen)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
    private var pageIndicator: some View {
        HStack(spacing: 6) {
            ForEach(0..<viewModel.totalPages, id: \.self) { index in
                if index == viewModel.currentIndex {
                    Capsule()
                        .fill(Color.blackPrimary)
                        .frame(width: 22, height: 6)
                } else {
                    Circle()
                        .fill(Color.blackPrimary.opacity(0.35))
                        .frame(width: 6, height: 6)
                }
            }
        }
    }
}

#Preview {
    OnboardingScreen(onConitune: {})
}
