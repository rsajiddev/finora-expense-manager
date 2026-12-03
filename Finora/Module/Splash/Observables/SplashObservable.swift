//
//  SplashObservable.swift
//  Finora
//
//  Created by RaZza on 18/07/2026.
//


import SwiftUI

// MARK: Animation Coordinator

@Observable
final class SplashObservable {

    // ── Logo
    var logoOpacity: Double = 0
    var logoGlowRadius: CGFloat = 60

    // ── Glow lines
    var glowOpacity:  Double  = 0

    // ── Text
    var titleOpacity: Double  = 0
    var titleOffset:  CGFloat = 22

    // ── Dots
    var dotsOpacity:  Double  = 0
    var dot1Opacity:  Double  = 0.45
    var dot2Opacity:  Double  = 0.75
    var dot3Opacity:  Double  = 1.0

    // ── Internal Tasks (all cancelled on disappear)
    private var blinkTask:  Task<Void, Never>?
    private var navTask:    Task<Void, Never>?

    
    func start(navigate: @escaping () -> Void) {
        animateLogo()
        animateGlowLines()
        animateText()
        animateDots()
        startBlinking()
        scheduleNavigation(navigate: navigate)
    }

    /// Called from onDisappear — guaranteed cleanup, no leaks.
    func cancel() {
        blinkTask?.cancel()
        navTask?.cancel()
    }

    
    private func animateLogo() {
        withAnimation(.easeOut(duration: 0.6)) {
            logoOpacity = 1.0
        }
    }

    private func animateGlowLines() {
        withAnimation(.easeIn(duration: 0.8).delay(0.3)) {
            glowOpacity = 1.0
        }
    }

    private func animateText() {
        withAnimation(.easeOut(duration: 0.5).delay(0.50)) {
            titleOpacity = 1.0
            titleOffset  = 0
        }
    }

    private func animateDots() {
        withAnimation(.easeIn(duration: 0.35).delay(0.75)) {
            dotsOpacity = 1.0
        }
    }

    private func startBlinking() {
        blinkTask = Task { @MainActor [weak self] in
            guard let self else { return }

            try? await Task.sleep(for: .seconds(1.0))

            while !Task.isCancelled {
                await self.blinkStep(d1: 1.0,  d2: 0.35, d3: 0.35)
                try? await Task.sleep(for: .milliseconds(340))
                guard !Task.isCancelled else { return }

                await self.blinkStep(d1: 0.35, d2: 1.0,  d3: 0.35)
                try? await Task.sleep(for: .milliseconds(340))
                guard !Task.isCancelled else { return }

                await self.blinkStep(d1: 0.35, d2: 0.35, d3: 1.0)
                try? await Task.sleep(for: .milliseconds(400))
            }
        }
    }

    @MainActor
    private func blinkStep(d1: Double, d2: Double, d3: Double) async {
        withAnimation(.easeInOut(duration: 0.28)) {
            dot1Opacity = d1
            dot2Opacity = d2
            dot3Opacity = d3
        }
    }


    private func scheduleNavigation(navigate: @escaping () -> Void) {
        navTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3.2))
            guard !Task.isCancelled else { return }
            navigate()
        }
    }
}
