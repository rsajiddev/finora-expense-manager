//
//  CustomColors.swift
//  Finora
//
//  Created by RaZza on 08/08/2026.
//

import Foundation
import SwiftUI

extension Color {
    static let whitePrimary = Color(hex: "#FFFFFF")
    static let blackPrimary = Color(hex: "#000000")
    static let textFieldPrimary = Color(hex: "#F4F4F4")

    static let incomeColor = Color(hex: "#016D49")
    static let expenseColor = Color(hex: "#B91A1A")

    static let homeBackground = Color(hex: "#F5F6F8")
    static let homeCardSurface = Color(hex: "#FFFFFF")
    static let homeHeroSurface = Color(hex: "#172126")
    static let homeIncomeAccent = Color(hex: "#58E9C0")
    static let homeExpenseAccent = Color(hex: "#EF3434")
    static let warningColor = Color(hex: "#E9A83D")
}

extension Color {

    init(hex: String) {
        let str = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        var value: UInt64 = 0
        Scanner(string: str).scanHexInt64(&value)
        let a: UInt64
        let r: UInt64
        let g: UInt64
        let b: UInt64

        switch str.count {

        case 3:
            (a, r, g, b) = (
                255, (value >> 8) * 17, (value >> 4 & 0xF) * 17,
                (value & 0xF) * 17
            )
        case 6:
            (a, r, g, b) = (255, value >> 16, value >> 8 & 0xFF, value & 0xFF)
        case 8:
            (a, r, g, b) = (
                value >> 24, value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF
            )
        default: (a, r, g, b) = (255, 255, 255, 255)

        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255

        )
    }

    var hexString: String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0

        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)

        return String(
            format: "%02X%02X%02X%02X",
            Int(a * 255),
            Int(r * 255),
            Int(g * 255),
            Int(b * 255)
        )
    }
}
