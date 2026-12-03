//
//  AddBudgetSheet.swift
//  Finora
//
//  Created by RaZza on 13/09/2026.
//

import SwiftUI
import SwiftData

struct AddBudgetSheet: View {
    @Environment(TransactionEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss

    @State private var budgetInput: String = ""
    private let quickAmounts: [Double] = [20000, 50000, 100000]
    private var parsedAmount: Double? {
        guard let value = Double(budgetInput), value > 0 else { return nil }
        return value
    }
    private var isUpdating: Bool { engine.monthlyBudget > 0 }

    private var dailyEquivalent: Double? {
        guard let amount = parsedAmount else { return nil }
        let daysInMonth = Calendar.current.range(of: .day, in: .month, for: .now)?.count ?? 30
        return amount / Double(daysInMonth)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.whitePrimary.ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    amountCard
                    dailyEquivalentLabel
                    quickAmountRow
                    Spacer(minLength: 24)

                    AppPrimaryButton(
                        title: isUpdating ? "Update Budget" : "Save Budget",
                        textColor: Color.whitePrimary,
                        backgroundColor: Color.blackPrimary,
                        action: saveBudget
                    )
                    .disabled(parsedAmount == nil)
                    .opacity(parsedAmount == nil ? 0.4 : 1)
                    .padding(.bottom, 12)
                   
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image("crossIcon")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color.blackPrimary)
                    }
                }
            }
            .onChange(of: budgetInput) { _, newValue in
                sanitize(newValue)
            }
        }
    }

    // MARK: Header
    private var header: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.blackPrimary.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.blackPrimary)
            }

            Text(isUpdating ? "Update Monthly Budget" : "Set Monthly Budget")
                .customFont(.poppinsMedium, size: .seventeen)
                .foregroundStyle(Color.blackPrimary)

            if isUpdating {
                Text("Current: \(engine.monthlyBudget.formatted(.number.precision(.fractionLength(0...2)))) \(UserDefaultsManager.shared.currency)")
                    .customFont(.poppinsRegular, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.5))
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 36)
    }

    // MARK: Amount Input
    private var amountCard: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(UserDefaultsManager.shared.currency)
                    .customFont(.poppinsMedium, size: .fifteen)
                    .foregroundStyle(Color.blackPrimary.opacity(0.4))
                
                TextField("0", text: $budgetInput,prompt: Text("0")
                    .foregroundStyle(Color.blackPrimary.opacity(0.25))
                )
                .keyboardType(.decimalPad)
                .submitLabel(.done)
                .tint(Color.blackPrimary)
                .onSubmit(saveBudget)
                .customFont(.poppinsSemiBold, size: .thirty)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.blackPrimary)
                .fixedSize(horizontal: true, vertical: false)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.blackPrimary.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.blackPrimary.opacity(0.08), lineWidth: 1.5)
                )
        )
        .padding(.horizontal, 24)
    }

    /// A live, genuinely useful piece of feedback rather than a
    /// static caption — shows what the typed budget means day to day.
    private var dailyEquivalentLabel: some View {
        Group {
            if let dailyEquivalent {
                Text("≈ \(dailyEquivalent.formatted(.number.precision(.fractionLength(0...0)))) \(UserDefaultsManager.shared.currency) / day")
                    .customFont(.poppinsRegular, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.45))
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: dailyEquivalent)
            } else {
                Text("Enter an amount to see your daily budget")
                    .customFont(.poppinsRegular, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.3))
            }
        }
        .padding(.top, 14)
        .frame(height: 16)
    }

    // MARK: Quick Amounts
    private var quickAmountRow: some View {
        HStack(spacing: 10) {
            ForEach(quickAmounts, id: \.self) { amount in
                let isSelected = parsedAmount == amount
                Button {
                    selectQuickAmount(amount)
                } label: {
                    Text(amount.formatted(.number.notation(.compactName)))
                        .customFont(.poppinsMedium, size: .thirteen)
                        .foregroundStyle(isSelected ? Color.blackPrimary : Color.blackPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.blackPrimary.opacity(0.12) : Color.clear)
                                .overlay(
                                    Capsule()
                                        .stroke(isSelected ? Color.blackPrimary.opacity(0.4) : Color.blackPrimary.opacity(0.15), lineWidth: 1)
                                )
                        )
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
    }

    // MARK: Actions
    private func selectQuickAmount(_ amount: Double) {
        budgetInput = String(format: "%.0f", amount)
    }

    private func saveBudget() {
        guard let value = parsedAmount else { return }
        engine.updateMonthlyBudget(value)
        dismiss()
    }

    /// Keeps the input to digits and a single decimal point — a
    /// defensive guard against decimal-pad edge cases on some locales.
    private func sanitize(_ newValue: String) {
        var filtered = newValue.filter { $0.isNumber || $0 == "." }
        if filtered.filter({ $0 == "." }).count > 1 {
            filtered = budgetInput
        }
        if filtered != budgetInput {
            budgetInput = filtered
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Transaction.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let engine = TransactionEngine(modelContext: container.mainContext)

    AddBudgetSheet()
        .environment(engine)
}
