//
//  CustomFont.swift
//  Finora
//
//  Created by RaZza on 08/06/2026.
//
import SwiftUI
import UIKit

extension View {
    func customFont(_ font: Poppins, size: FontSize) -> some View {
        return self.font(.custom(font.rawValue, size: size.rawValue, relativeTo: .body))
    }
}

enum Poppins: String, CaseIterable {
    case poppinsMedium = "Poppins-Medium"
    case poppinsRegular = "Poppins-Regular"
    case poppinsBold = "Poppins-Bold"
    case poppinsSemiBold = "Poppins-SemiBold"
    case poppinsLight = "Poppins-Light"
}


enum FontSize: CGFloat {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case eleven = 11
    case twelve = 12
    case thirteen = 13
    case fourteen = 14
    case fifteen = 15
    case sixteen = 16
    case seventeen = 17
    case eighteen = 18
    case nineteen = 19
    case twenty = 20
    case twentyOne = 21
    case twentyTwo = 22
    case twentyThree = 23
    case twentyFour = 24
    case twentyFive = 25
    case twentySix = 26
    case twentySeven = 27
    case twentyEight = 28
    case twentyNine = 29
    case thirty = 30
    case thirtyOne = 31
    case thirtyTwo = 32
    case thirtyThree = 33
    case thirtyFour = 34
    case thirtyFive = 35
    case thirtySix = 36
    case thirtySeven = 37
    case thirtyEight = 38
    case thirtyNine = 39
    case forty = 40
    case fortyOne = 41
    case fortyTwo = 42
    case fortyThree = 43
    case fortyFour = 44
    case fortyFive = 45
    case fortySix = 46
    case fortySeven = 47
    case fortyEight = 48
    case fortyNine = 49
    case fifty = 50
}
