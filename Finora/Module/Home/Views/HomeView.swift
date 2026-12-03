//
//  HomeView.swift
//  Finora
//
//  Created by RaZza on 13/09/2026.
//

import SwiftData
import SwiftUI
import UIKit

private enum HomeCurrency {
    static func text(_ amount: Double, sign: String = "") -> String {
        "\(sign)\(UserDefaultsManager.shared.currency) \(amount.formatted(.number.precision(.fractionLength(0...2))))"
    }
}

struct HomeView: View {
    @Environment(TransactionEngine.self) private var engine
    @Environment(\.scenePhase) private var scenePhase

    @State private var isAddBudgetPresented = false
    @State private var hideAmounts = UserDefaultsManager.shared.hideBudgetAmounts

    // TODO: Wire to Transactions tab in Week 2.
    var onSeeAll: (() -> Void)? = nil
    // TODO: Wire to Add Transaction form in Week 2.
    var onAddTransaction: (() -> Void)? = nil

    private var summary: HomeSummary { engine.homeSummary }
    private var username: String { UserDefaultsManager.shared.username }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.homeBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    budgetCard
                    weeklyCards
                    statCards
                    recentSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 96)
            }

            addButton
                .padding(.trailing, 20)
                .padding(.bottom, 20)
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isAddBudgetPresented) {
            AddBudgetSheet()
                .presentationDragIndicator(.visible)
                .presentationDetents([.large])
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { engine.refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            engine.refresh()
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(spacing: 12) {
            Text(initials)
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(Color.whitePrimary)
                .frame(width: 44, height: 44)
                .background(Color.homeHeroSurface, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Hi, \(username)")
                    .customFont(.poppinsSemiBold, size: .twenty)
                    .foregroundStyle(Color.blackPrimary)
                    .lineLimit(1)
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)))
                    .customFont(.poppinsRegular, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }

    private var initials: String {
        let words = username.split(whereSeparator: \.isWhitespace)
        if words.count > 1 {
            return String(words.prefix(2).compactMap(\.first)).uppercased()
        }
        return String(username.prefix(2)).uppercased()
    }

    // MARK: - Hero Budget Card
    private var budgetCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("MONTHLY BUDGET")
                    .customFont(.poppinsMedium, size: .eleven)
                    .tracking(1)

                Text(Date.now.formatted(.dateTime.month(.abbreviated).year()))
                    .customFont(.poppinsMedium, size: .ten)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color.whitePrimary.opacity(0.14), in: Capsule())

                Spacer(minLength: 0)

                Button(action: toggleHidden) {
                    Image(systemName: hideAmounts ? "eye.slash" : "eye")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(hideAmounts ? "Show budget amounts" : "Hide budget amounts")

                Image(systemName: "pencil")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.whitePrimary.opacity(0.8))
                    .accessibilityHidden(true)
            }

            if summary.monthlyBudget <= 0 {
                Text("Set your monthly budget")
                    .customFont(.poppinsSemiBold, size: .twentyTwo)
                    .foregroundStyle(Color.whitePrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if summary.isOverBudget {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Over budget by \(hiddenText(HomeCurrency.text(summary.overBudgetAmount)))")
                        .customFont(.poppinsSemiBold, size: .twentyFour)
                        .foregroundStyle(Color.homeExpenseAccent)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)

                    Text("Limit \(hiddenText(HomeCurrency.text(summary.monthlyBudget)))")
                        .customFont(.poppinsRegular, size: .eleven)
                        .foregroundStyle(Color.whitePrimary.opacity(0.65))
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("AVAILABLE TO SPEND")
                        .customFont(.poppinsMedium, size: .ten)
                        .foregroundStyle(Color.whitePrimary.opacity(0.65))

                    Text(hiddenText(HomeCurrency.text(summary.remaining)))
                        .customFont(.poppinsSemiBold, size: .twentyEight)
                        .foregroundStyle(Color.whitePrimary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                        .animation(.easeInOut(duration: 0.2), value: hideAmounts)

                    Text("remaining of \(hiddenText(HomeCurrency.text(summary.monthlyBudget))) limit")
                        .customFont(.poppinsRegular, size: .eleven)
                        .foregroundStyle(Color.whitePrimary.opacity(0.65))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }

            if summary.monthlyBudget > 0 {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.whitePrimary.opacity(0.16))
                        Capsule()
                            .fill(progressColor)
                            .frame(width: geometry.size.width * (summary.isOverBudget ? 1 : summary.usedFraction))
                    }
                }
                .frame(height: 7)

                HStack(spacing: 8) {
                    Text("\(summary.availablePercent)% of limit available")
                    Spacer(minLength: 8)
                    Text("Spent \(hiddenText(HomeCurrency.text(summary.monthSpent))) of \(hiddenText(HomeCurrency.text(summary.monthlyBudget)))")
                        .multilineTextAlignment(.trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .customFont(.poppinsRegular, size: .ten)
                .foregroundStyle(Color.whitePrimary.opacity(0.78))
            }
        }
        .padding(20)
        .foregroundStyle(Color.whitePrimary)
        .cardSurface(color: Color.homeHeroSurface, radius: 24)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onTapGesture { isAddBudgetPresented = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(budgetAccessibilityLabel)
        .accessibilityHint("Double tap to edit monthly budget")
    }

    private var budgetAccessibilityLabel: String {
        if summary.monthlyBudget <= 0 {
            return "Monthly budget not set. Set your monthly budget."
        }
        if hideAmounts {
            return "Monthly budget, amounts hidden, \(summary.availablePercent) percent of limit available."
        }
        if summary.isOverBudget {
            return "Monthly budget, over budget by \(HomeCurrency.text(summary.overBudgetAmount)), spent \(HomeCurrency.text(summary.monthSpent)) of \(HomeCurrency.text(summary.monthlyBudget))."
        }
        return "Monthly budget, available to spend \(HomeCurrency.text(summary.remaining)), \(summary.availablePercent) percent of limit available, spent \(HomeCurrency.text(summary.monthSpent)) of \(HomeCurrency.text(summary.monthlyBudget))."
    }

    private var progressColor: Color {
        if summary.isOverBudget || summary.usedFraction >= 1 {
            return .homeExpenseAccent
        }
        if summary.usedFraction >= 0.8 {
            return .warningColor
        }
        return .homeIncomeAccent
    }

    private func hiddenText(_ value: String) -> String {
        hideAmounts ? "••••" : value
    }

    private func toggleHidden() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        hideAmounts.toggle()
        UserDefaultsManager.shared.hideBudgetAmounts = hideAmounts
    }

    // MARK: - Weekly Cards
    private var weeklyCards: some View {
        HStack(spacing: 12) {
            metricCard(
                title: "Weekly Income",
                icon: "arrow.up",
                amount: HomeCurrency.text(summary.weeklyIncome, sign: "+"),
                amountColor: .incomeColor,
                subtitle: incomeSubtitle,
                isAlertSubtitle: false,
                tint: .incomeColor
            )
            metricCard(
                title: "Weekly Expense",
                icon: "arrow.down",
                amount: HomeCurrency.text(summary.weeklyExpense, sign: "−"),
                amountColor: .expenseColor,
                subtitle: expenseSubtitle,
                isAlertSubtitle: (summary.weeklyTargetDelta ?? 0) < 0,
                tint: .expenseColor
            )
        }
    }

    private var incomeSubtitle: String {
        guard let change = summary.weeklyIncomeChangePercent else {
            return "No data last week"
        }
        return "\(change >= 0 ? "+" : "")\(Int(change.rounded()))% vs last week"
    }

    private var expenseSubtitle: String {
        guard let delta = summary.weeklyTargetDelta else {
            return "Set a budget to see your target"
        }
        return "\(delta >= 0 ? "Under" : "Over") target by \(HomeCurrency.text(abs(delta)))"
    }

    private func metricCard(
        title: String,
        icon: String,
        amount: String,
        amountColor: Color,
        subtitle: String,
        isAlertSubtitle: Bool,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 30, height: 30)
                    .background(tint.opacity(0.12), in: Circle())

                Text(title)
                    .customFont(.poppinsMedium, size: .twelve)
                    .foregroundStyle(Color.blackPrimary.opacity(0.7))
                    .lineLimit(2)
            }

            Text(amount)
                .customFont(.poppinsSemiBold, size: .eighteen)
                .foregroundStyle(amountColor)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.55)

            Text(subtitle)
                .customFont(.poppinsRegular, size: .ten)
                .foregroundStyle(isAlertSubtitle ? Color.expenseColor : Color.blackPrimary.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .padding(14)
        .cardSurface(radius: 18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(amount), \(subtitle)")
    }

    // MARK: - Compact Stat Cards
    private var statCards: some View {
        HStack(spacing: 10) {
            statCard(
                title: "Spent Today",
                value: HomeCurrency.text(summary.spentToday),
                color: .blackPrimary
            )
            statCard(
                title: "Safe to spend / day",
                value: summary.safeToSpendPerDay.map { HomeCurrency.text($0) } ?? "-",
                color: .blackPrimary
            )
            statCard(
                title: "Net Savings",
                value: HomeCurrency.text(abs(summary.netSavings), sign: summary.netSavings >= 0 ? "+" : "−"),
                color: summary.netSavings >= 0 ? .incomeColor : .expenseColor
            )
        }
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .customFont(.poppinsRegular, size: .ten)
                .foregroundStyle(Color.blackPrimary.opacity(0.58))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(value)
                .customFont(.poppinsSemiBold, size: .thirteen)
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, minHeight: 74)
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
        .cardSurface(radius: 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value)")
    }

    // MARK: - Recent Activity
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("Recent Activity")
                    .customFont(.poppinsSemiBold, size: .seventeen)
                    .foregroundStyle(Color.blackPrimary)

                Text("\(summary.transactionCount)")
                    .customFont(.poppinsMedium, size: .ten)
                    .foregroundStyle(Color.blackPrimary.opacity(0.7))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blackPrimary.opacity(0.07), in: Capsule())

                Spacer()

                Button {
                    onSeeAll?()
                } label: {
                    Text("See all")
                        .customFont(.poppinsSemiBold, size: .twelve)
                        .foregroundStyle(Color.incomeColor)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                }
            }

            if summary.recent.isEmpty {
                emptyState
            } else {
                VStack(spacing: 8) {
                    ForEach(summary.recent, id: \.persistentModelID) { transaction in
                        HomeTransactionRow(transaction: transaction)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 25))
                .foregroundStyle(Color.blackPrimary.opacity(0.4))

            Text("No transactions yet")
                .customFont(.poppinsSemiBold, size: .fourteen)
                .foregroundStyle(Color.blackPrimary)

            Button {
                onAddTransaction?()
            } label: {
                Text("Add your first transaction")
                    .customFont(.poppinsMedium, size: .twelve)
                    .foregroundStyle(Color.incomeColor)
                    .frame(minHeight: 44)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .cardSurface(radius: 18)
    }

    // MARK: - Floating Add Button
    private var addButton: some View {
        Button {
            onAddTransaction?()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Color.whitePrimary)
                .frame(width: 56, height: 56)
                .background(Color.blackPrimary, in: Circle())
        }
        .accessibilityLabel("Add transaction")
    }
}

private struct HomeTransactionRow: View {
    let transaction: Transaction
    private var isIncome: Bool { transaction.type == .income }

    var body: some View {
        HStack(spacing: 12) {
            Text(transaction.category.emoji)
                .font(.system(size: 20))
                .frame(width: 48, height: 48)
                .background((isIncome ? Color.incomeColor : Color.expenseColor).opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.amountTitle)
                    .customFont(.poppinsMedium, size: .fourteen)
                    .foregroundStyle(Color.blackPrimary)
                    .lineLimit(1)

                Text("\(transaction.category.rawValue) · \(transaction.date.formatted(.dateTime.day().month(.abbreviated)))")
                    .customFont(.poppinsRegular, size: .eleven)
                    .foregroundStyle(Color.blackPrimary.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(HomeCurrency.text(transaction.amount, sign: isIncome ? "+" : "−"))
                .customFont(.poppinsSemiBold, size: .fourteen)
                .foregroundStyle(isIncome ? Color.incomeColor : Color.expenseColor)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .padding(14)
        .cardSurface(radius: 18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(isIncome ? "Income" : "Expense"), \(transaction.amountTitle), \(transaction.category.rawValue), \(transaction.date.formatted(date: .complete, time: .omitted)), \(isIncome ? "plus" : "minus") \(HomeCurrency.text(transaction.amount))")
    }
}

#if DEBUG
enum HomeSampleData {
    static func makeEngine(
        budget: Double,
        hideAmounts: Bool = false,
        largeNumbers: Bool = false,
        empty: Bool = false
    ) -> TransactionEngine? {
        guard let container = try? ModelContainer(
            for: Transaction.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ) else { return nil }

        UserDefaultsManager.shared.hideBudgetAmounts = hideAmounts
        if !empty {
            seed(into: container.mainContext, largeNumbers: largeNumbers)
        }
        let engine = TransactionEngine(modelContext: container.mainContext)
        engine.updateMonthlyBudget(budget)
        return engine
    }

    static func seed(into context: ModelContext, largeNumbers: Bool = false) {
        let now = Date.now
        let cal = Calendar.current
        let scale: Double = largeNumbers ? 100_000 : 1
        let samples: [(Double, Int, String, TransactionCategory, TransactionType)] = [
            (850 * scale, 0, "Freelance UI Design", .other, .income),
            (64.20 * scale, 0, "Groceries & Essentials", .food, .expense),
            (6.75 * scale, -1, "Morning Coffee", .coffee, .expense),
            (45 * scale, -2, "Metro Transit Pass", .travel, .expense),
            (400 * scale, -3, "Consulting Bonus", .other, .income),
            (120 * scale, -8, "Electric Utility Bill", .utilities, .expense),
            (950 * scale, -9, "Previous Week Retainer", .other, .income)
        ]
        for item in samples {
            
            let date = cal.date(byAdding: .day, value: item.1, to: now) ?? now
            context.insert(Transaction(amount: item.0, date: date, amountTitle: item.2, category: item.3, type: item.4))
        }
        try? context.save()
    }
}

#Preview("Empty") {
    if let engine = HomeSampleData.makeEngine(budget: 4500, empty: true) {
        HomeView().environment(engine)
    }
}

#Preview("Normal") {
    if let engine = HomeSampleData.makeEngine(budget: 4500) {
        HomeView().environment(engine)
    }
}

#Preview("Over Budget") {
    if let engine = HomeSampleData.makeEngine(budget: 150) {
        HomeView().environment(engine)
    }
}

#Preview("No Budget") {
    if let engine = HomeSampleData.makeEngine(budget: 0) {
        HomeView().environment(engine)
    }
}

#Preview("Hidden Amounts") {
    if let engine = HomeSampleData.makeEngine(budget: 4500, hideAmounts: true) {
        HomeView().environment(engine)
    }
}

#Preview("Very Large Numbers") {
    if let engine = HomeSampleData.makeEngine(budget: 250_000_000, largeNumbers: true) {
        HomeView().environment(engine)
    }
}
#endif
