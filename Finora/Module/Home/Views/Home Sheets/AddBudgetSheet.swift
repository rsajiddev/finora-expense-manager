//
//  AddBudgetSheet.swift
//  Finora
//
//  Created by RaZza on 13/09/2026.
//

import SwiftData
import SwiftUI
import UIKit

struct AddBudgetSheet: View {
    @Environment(TransactionEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss

    @State private var rawDigits = ""
    @State private var showSaveError = false
    @FocusState private var isAmountFocused: Bool

    private let quickAmounts: [Int] = [20_000, 50_000, 100_000]
    private var currency: String { UserDefaultsManager.shared.currency }
    private var isUpdating: Bool { engine.monthlyBudget > 0 }

    private var parsedAmount: Double? {
        guard let value = Int(rawDigits), value > 0 else { return nil }
        return Double(value)
    }

    private var canSave: Bool {
        guard let parsedAmount else { return false }
        return parsedAmount != engine.monthlyBudget
    }

    private var digitsBinding: Binding<String> {
        Binding(
            get: { rawDigits },
            set: { newValue in
                let filtered = String(newValue.filter(\.isNumber).prefix(9))
                if filtered != rawDigits {
                    rawDigits = filtered
                    showSaveError = false
                }
            }
        )
    }

    private var formattedInput: String {
        guard let number = Int(rawDigits) else { return "" }
        return number.formatted(.number.grouping(.automatic))
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    amountCard
                    quickAmountRow
                    insightCard

                    if showSaveError {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text("Enter a valid budget between 1 and 999,999,999.")
                        }
                        .customFont(.poppinsRegular, size: .twelve)
                        .foregroundStyle(Color.expenseColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    AppPrimaryButton(
                        title: isUpdating ? "Update Budget" : "Save Budget",
                        textColor: .whitePrimary,
                        backgroundColor: .blackPrimary,
                        action: saveBudget
                    )
                    .disabled(!canSave)
                    .opacity(canSave ? 1 : 0.4)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .background(Color.homeBackground.ignoresSafeArea())
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isAmountFocused = false }
                    .customFont(.poppinsSemiBold, size: .fourteen)
                    .foregroundStyle(Color.blackPrimary)
            }
        }
        .onAppear {
            if isUpdating, rawDigits.isEmpty {
                rawDigits = String(min(Int(engine.monthlyBudget.rounded()), 999_999_999))
            }
            isAmountFocused = true
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image("crossIcon")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .foregroundStyle(Color.blackPrimary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close")

            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    // MARK: - Header
    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.pie.fill")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color.blackPrimary)
                .frame(width: 48, height: 48)
                .background(Color.blackPrimary.opacity(0.08), in: Circle())
                .accessibilityHidden(true)

            Text(isUpdating ? "Update Monthly Budget" : "Set Monthly Budget")
                .customFont(.poppinsSemiBold, size: .twenty)
                .foregroundStyle(Color.blackPrimary)
                .multilineTextAlignment(.center)

            if isUpdating {
                Text("Current: \(formatAmount(engine.monthlyBudget)) \(currency)")
                    .customFont(.poppinsRegular, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.6))
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Hero Amount Field
    private var amountCard: some View {
        ZStack {
            TextField("", text: digitsBinding)
                .keyboardType(.numberPad)
                .focused($isAmountFocused)
                .foregroundStyle(.clear)
                .tint(.clear)
                .accessibilityLabel("Monthly budget amount")
                .accessibilityValue(rawDigits.isEmpty ? "Empty" : "\(formattedInput) \(currency)")

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(currency)
                    .customFont(.poppinsMedium, size: .sixteen)
                    .foregroundStyle(Color.blackPrimary.opacity(0.45))

                Text(formattedInput.isEmpty ? "0" : formattedInput)
                    .customFont(.poppinsSemiBold, size: .thirtySix)
                    .foregroundStyle(rawDigits.isEmpty ? Color.blackPrimary.opacity(0.25) : Color.blackPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.15), value: rawDigits)
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
        }
        .frame(maxWidth: .infinity, minHeight: 88)
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .cardSurface(radius: 20)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture { isAmountFocused = true }
    }

    // MARK: - Quick Amount Chips
    private var quickAmountRow: some View {
        HStack(spacing: 10) {
            ForEach(quickAmounts, id: \.self) { amount in
                let isSelected = Int(rawDigits) == amount
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    rawDigits = String(amount)
                    showSaveError = false
                } label: {
                    Text(amount.formatted(.number.notation(.compactName)))
                        .customFont(.poppinsMedium, size: .thirteen)
                        .foregroundStyle(isSelected ? Color.whitePrimary : Color.blackPrimary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isSelected ? Color.homeHeroSurface : Color.homeCardSurface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(isSelected ? Color.clear : Color.blackPrimary.opacity(0.1), lineWidth: 1)
                        )
                }
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    // MARK: - Live Insight Card
    private var insightCard: some View {
        Group {
            if let amount = parsedAmount {
                let preview = engine.budgetPreview(for: amount)
                if preview.isBelowSpent {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.expenseColor)
                            .padding(.top, 2)

                        Text("Below this month's spending (\(formatCurrency(engine.homeSummary.monthSpent))). You will show as over budget by \(formatCurrency(preview.overBy)).")
                            .customFont(.poppinsRegular, size: .twelve)
                            .foregroundStyle(Color.expenseColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .cardSurface(radius: 18)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Warning. Below this month's spending of \(formatCurrency(engine.homeSummary.monthSpent)). You will show as over budget by \(formatCurrency(preview.overBy)).")
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Color.incomeColor)
                            Text("Remaining after update: \(formatCurrency(preview.remaining))")
                                .customFont(.poppinsMedium, size: .thirteen)
                                .foregroundStyle(Color.blackPrimary)
                                .monospacedDigit()
                        }

                        Text("Safe to spend about \(formatCurrency(preview.safeToSpendPerDay)) / day for the rest of the month")
                            .customFont(.poppinsRegular, size: .twelve)
                            .foregroundStyle(Color.blackPrimary.opacity(0.6))
                            .monospacedDigit()
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .cardSurface(radius: 18)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Remaining after update \(formatCurrency(preview.remaining)). Safe to spend about \(formatCurrency(preview.safeToSpendPerDay)) per day for the rest of the month.")
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.blackPrimary.opacity(0.45))
                    Text("Enter a monthly limit to preview your daily target.")
                        .customFont(.poppinsRegular, size: .twelve)
                        .foregroundStyle(Color.blackPrimary.opacity(0.55))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .cardSurface(radius: 18)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Enter a monthly limit to preview your daily target.")
            }
        }
        .animation(.easeInOut(duration: 0.2), value: parsedAmount)
    }

    // MARK: - Helpers
    private func saveBudget() {
        guard let value = parsedAmount else { return }
        if engine.updateMonthlyBudget(value) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss()
        } else {
            showSaveError = true
        }
    }

    private func formatAmount(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)))
    }

    private func formatCurrency(_ value: Double) -> String {
        "\(currency) \(value.formatted(.number.precision(.fractionLength(0...2))))"
    }
}

#if DEBUG
private enum AddBudgetPreviewFactory {
    static func makeEngine(budget: Double, spent: Double = 0) -> TransactionEngine? {
        guard let container = try? ModelContainer(
            for: Transaction.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ) else { return nil }
        if spent > 0 {
            container.mainContext.insert(
                Transaction(amount: spent, date: .now, amountTitle: "Monthly Expenses", category: .other, type: .expense)
            )
            try? container.mainContext.save()
        }
        if budget <= 0 {
            UserDefaultsManager.shared.monthlyBudget = 0
        }
        let engine = TransactionEngine(modelContext: container.mainContext)
        if budget > 0 {
            engine.updateMonthlyBudget(budget)
        }
        return engine
    }
}

#Preview("First Time (No Budget)") {
    if let engine = AddBudgetPreviewFactory.makeEngine(budget: 0) {
        AddBudgetSheet().environment(engine)
    }
}

#Preview("Updating Existing Budget") {
    if let engine = AddBudgetPreviewFactory.makeEngine(budget: 50_000, spent: 18_500) {
        AddBudgetSheet().environment(engine)
    }
}

#Preview("Below Spent Warning") {
    if let engine = AddBudgetPreviewFactory.makeEngine(budget: 20_000, spent: 35_000) {
        AddBudgetSheet().environment(engine)
    }
}

#Preview("Very Large Number") {
    if let engine = AddBudgetPreviewFactory.makeEngine(budget: 950_000_000, spent: 120_000_000) {
        AddBudgetSheet().environment(engine)
    }
}

#Preview("Accessibility XXXL") {
    if let engine = AddBudgetPreviewFactory.makeEngine(budget: 50_000, spent: 18_500) {
        AddBudgetSheet()
            .environment(engine)
            .environment(\.dynamicTypeSize, .accessibility5)
    }
}
#endif
