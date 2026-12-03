//
//  Transaction.swift
//  Finora
//
//  Created by RaZza on 09/08/2026.
//

import Foundation
import SwiftData

/// shared single enum for home, bill split and statistics view
enum TransactionCategory: String, CaseIterable, Codable {
    case food = "Food"
    case drinks = "Drinks"
    case tea = "Tea"
    case coffee = "Coffee"
    case home = "Home"
    case travel = "Travel"
    case utilities = "Utilities"
    case entertainment = "Entertainment"
    case health = "Health"
    case shopping = "Shopping"
    case other = "Other"

    var emoji: String {
        switch self {
        case .food: return "🍽️"
        case .drinks: return "🥤"
        case .tea: return "🍵"
        case .coffee: return "☕"
        case .home: return "🏠"
        case .travel: return "🚗"
        case .utilities: return "⚡️"
        case .entertainment: return "🎬"
        case .health: return "🚑"
        case .shopping: return "🛍️"
        case .other: return "➕"
        }
    }
}

enum TransactionType: String, CaseIterable, Codable {
    case income = "Income", expense = "Expense"
}


@Model
class Transaction: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var category: TransactionCategory
    var amount: Double
    var date: Date
    var amountTitle: String
    var type: TransactionType
    var notes: String? = nil

    init(id: UUID = UUID(), amount: Double, date: Date, amountTitle: String, category: TransactionCategory, type: TransactionType, notes: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.amountTitle = amountTitle
        self.category = category
        self.type = type
        self.notes = notes
    }
}

