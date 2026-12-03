//
//  UserDefaultsManager.swift
//  Finora
//
//  Created by RaZza on 05/08/2026.
//


import Foundation

// MARK:  Keys
private enum Keys {
    static let onboarding = "onboarding"
    static let isPremium = "isPremium"
    static let username = "username"
    static let currency = "currency"
    static let monthlyBudget = "monthlyBudget"
    static let hideBudgetAmounts = "hideBudgetAmounts"
}

class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    private let userDefaults = UserDefaults.standard
    
    private init() {}
    
    // MARK: Onboarding State
    var isOnboarding: Bool {
        get { userDefaults.bool(forKey: Keys.onboarding) }
        set { userDefaults.set(newValue, forKey: Keys.onboarding) }
    }
    
    // MARK:  Premium State
    var isPremium: Bool {
        get { userDefaults.bool(forKey: Keys.isPremium) }
        set { userDefaults.set(newValue, forKey: Keys.isPremium) }
    }

    // MARK:  Username State
    var username: String {
        get { (userDefaults.string(forKey: Keys.username)) ?? "Ali" }
        set { userDefaults.set(newValue, forKey: Keys.username) }
    }
    
    // MARK:  Currency State
    var currency: String {
        get { (userDefaults.string(forKey: Keys.currency)) ?? "RS" }
        set { userDefaults.set(newValue, forKey: Keys.currency) }
    }
    
    // MARK:  Currency State
    var monthlyBudget: Double {
        get { (userDefaults.double(forKey: Keys.monthlyBudget)) }
        set { userDefaults.set(newValue, forKey: Keys.monthlyBudget) }
    }

    var hideBudgetAmounts: Bool {
        get { userDefaults.bool(forKey: Keys.hideBudgetAmounts) }
        set { userDefaults.set(newValue, forKey: Keys.hideBudgetAmounts) }
    }

}
