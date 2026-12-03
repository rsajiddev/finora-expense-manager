//
//  InitialSetupObservable.swift
//  Finora
//
//  Created by RaZza on 10/08/2026.
//


import SwiftUI
import Observation // Required for @Observable

struct CurrencyOption: Identifiable, Hashable {
    let id: String
    let code: String
    let symbol: String
    let name: String
}

@Observable
final class InitialSetupObservable {

    // MARK:  Inputs (Bindable)
    var name: String = ""
    var selectedCurrencyCode: String = ""
    var searchText: String = ""

    // MARK:  State (Read-only for the View)
    private(set) var allCurrencies: [CurrencyOption] = []

    // MARK:  Computed Outputs
    var filteredCurrencies: [CurrencyOption] {
        if searchText.isEmpty {
            return allCurrencies
        }
        return allCurrencies.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.code.localizedCaseInsensitiveContains(searchText)
        }
    }

    var selectedCurrency: CurrencyOption? {
        allCurrencies.first { $0.code == selectedCurrencyCode }
    }

    var isContinueEnabled: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !selectedCurrencyCode.isEmpty
    }

    // MARK:  Init
    init() {
        loadCurrencies()
        setDefaultCurrency()
    }

    // MARK: Private Logic
    private func loadCurrencies() {
        let locales = Locale.availableIdentifiers.map { Locale(identifier: $0) }
        var currencyDict: [String: CurrencyOption] = [:]

        for locale in locales {
            guard let currency = locale.currency,
                  !currency.identifier.isEmpty else { continue }
            let code = currency.identifier
            let symbol = locale.currencySymbol ?? code
            let name = locale.localizedString(forCurrencyCode: code) ?? code

            if currencyDict[code] == nil {
                currencyDict[code] = CurrencyOption(
                    id: code,
                    code: code,
                    symbol: symbol,
                    name: name
                )
            }
        }

        allCurrencies = currencyDict.values.sorted { $0.code < $1.code }
    }

    private func setDefaultCurrency() {
        if let currentCurrency = Locale.current.currency?.identifier {
            selectedCurrencyCode = currentCurrency
        } else {
            selectedCurrencyCode = "USD"
        }
    }

    // MARK: - Actions
    func saveAndContinue(completion: () -> Void) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, !selectedCurrencyCode.isEmpty else { return }

        UserDefaultsManager.shared.username = cleanName
        UserDefaultsManager.shared.currency = selectedCurrencyCode

        completion()
    }

    func resetSearch() {
        searchText = ""
    }
}
