//
//  SplashScreen.swift
//  Finora
//
//  Created by RaZza on 18/07/2026.
//


import SwiftUI

struct SplashScreen: View {
    @Environment(Router.self) private var router
    @State private var coordinator = SplashObservable()

    var body: some View {
        ZStack {
            Color.white

            VStack(spacing: 0) {
                Spacer()
                splashLogoSection
                splashTextContainer
                Spacer()
                splashDotsContainer
                    .padding(.bottom, 60)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            coordinator.start {
//                if UserDefaultsManager.shared.isOnboarding {
                    router.pushFromSplash(.tabSection)
//                } else {
//                    router.pushFromSplash(.onboarding)
//                }
            }
        }
        .onDisappear {
            coordinator.cancel()
        }
    }
   
    private var splashLogoSection: some View {
        ZStack {
            Image("finoraLogo")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 170, height: 180)
                .foregroundStyle(Color.blackPrimary)
//                .background(Color.red)
        }
        .opacity(coordinator.logoOpacity)
    }
    
    private var splashTextContainer: some View {
        VStack(spacing: 0) {

            Text("Finora")
                .customFont(.poppinsBold, size: .forty)
                .foregroundStyle(Color.blackPrimary)
                .tracking(1.5)

            Text("Split smart. Spend wiser.")
                .customFont(.poppinsMedium, size: .fifteen)
                .foregroundStyle(.black.opacity(0.7))
                .tracking(0.4)
                .padding(.top, 8)
        }
        .opacity(coordinator.titleOpacity)
        .offset(y: coordinator.titleOffset)
//        .padding(.top, 24)
    }
    
    private var splashDotsContainer: some View {
        HStack(spacing: 10) {
            dot(opacity: coordinator.dot1Opacity)
            dot(opacity: coordinator.dot2Opacity)
            dot(opacity: coordinator.dot3Opacity)
        }
        .opacity(coordinator.dotsOpacity)
        .padding(.top, 20)
    }

    private func dot(opacity: Double) -> some View {
        Circle()
            .fill(Color.blackPrimary.opacity(opacity))
            .frame(width: 7, height: 7)
    }
}


#Preview {
    SplashScreen()
        .environment(Router())
}

