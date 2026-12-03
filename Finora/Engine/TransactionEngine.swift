import Foundation
import SwiftData
import Observation

enum LedgerTypeFilter: String, CaseIterable, Identifiable {
    case all, income, expense
    var id: String { rawValue }
}

enum LedgerSortField: String, CaseIterable, Identifiable {
    case date, amount, category, type
    var id: String { rawValue }
}

enum LedgerSortDirection: String, CaseIterable, Identifiable {
    case ascending, descending
    var id: String { rawValue }
}

struct LedgerQuery {
    var searchText = ""
    var typeFilter: LedgerTypeFilter = .all
    var categoryFilter: TransactionCategory?
    var dateRange: DateInterval?
    var sortField: LedgerSortField = .date
    var sortDirection: LedgerSortDirection = .descending
}

struct LedgerDaySection: Identifiable {
    var day: Date
    var transactions: [Transaction]
    var dailyNet: Double
    var id: Date { day }
}

struct LedgerSummary {
    var income: Double
    var expense: Double
    var count: Int
}

struct LedgerResult {
    var transactions: [Transaction]
    var daySections: [LedgerDaySection]
    var summary: LedgerSummary
}

struct DeletedTransaction {
    let id: UUID
    let amount: Double
    let date: Date
    let title: String
    let category: TransactionCategory
    let type: TransactionType
    let notes: String?
}

struct BudgetPreview {
    let remaining: Double
    let safeToSpendPerDay: Double
    let isBelowSpent: Bool
    let overBy: Double
}

struct HomeSummary {
    var monthlyBudget: Double
    var monthIncome: Double
    var monthSpent: Double
    var remaining: Double
    var isOverBudget: Bool
    var overBudgetAmount: Double
    var usedFraction: Double
    var availablePercent: Int
    var spentToday: Double
    var safeToSpendPerDay: Double?
    var weeklyIncome: Double
    var weeklyExpense: Double
    var weeklyIncomeChangePercent: Double?
    var weeklyTargetDelta: Double?
    var netSavings: Double
    var recent: [Transaction]
    var transactionCount: Int
}

@Observable
@MainActor
final class TransactionEngine {
    private let modelContext: ModelContext
    private(set) var transactions: [Transaction] = [] { didSet { recomputeSummary() } }
    private(set) var monthlyBudget: Double { didSet { recomputeSummary() } }
    private(set) var homeSummary: HomeSummary
    private var referenceDate: Date

    init(modelContext: ModelContext, referenceDate: Date = .now) {
        self.modelContext = modelContext
        self.referenceDate = referenceDate
        monthlyBudget = UserDefaultsManager.shared.monthlyBudget
        homeSummary = HomeSummary(monthlyBudget: 0, monthIncome: 0, monthSpent: 0, remaining: 0, isOverBudget: false, overBudgetAmount: 0, usedFraction: 0, availablePercent: 0, spentToday: 0, safeToSpendPerDay: nil, weeklyIncome: 0, weeklyExpense: 0, weeklyIncomeChangePercent: nil, weeklyTargetDelta: nil, netSavings: 0, recent: [], transactionCount: 0)
        fetchAll()
    }

    func fetchAll() {
        let descriptor = FetchDescriptor<Transaction>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        transactions = (try? modelContext.fetch(descriptor)) ?? []
    }

    func refresh(referenceDate: Date = .now) {
        self.referenceDate = referenceDate
        fetchAll()
    }

    @discardableResult
    func updateMonthlyBudget(_ value: Double) -> Bool {
        guard value.isFinite, value > 0, value <= 999_999_999 else { return false }
        monthlyBudget = value
        UserDefaultsManager.shared.monthlyBudget = value
        return true
    }

    func budgetPreview(for budget: Double) -> BudgetPreview {
        let calendar = Calendar.current
        let monthDays = calendar.range(of: .day, in: .month, for: referenceDate)?.count ?? 30
        let day = calendar.component(.day, from: referenceDate)
        let daysLeft = max(monthDays - day + 1, 1)
        let spent = homeSummary.monthSpent
        let remaining = budget - spent
        return BudgetPreview(
            remaining: remaining,
            safeToSpendPerDay: max(remaining, 0) / Double(daysLeft),
            isBelowSpent: budget < spent,
            overBy: max(spent - budget, 0)
        )
    }

    @discardableResult
    func addTransaction(amount: Double, title: String, category: TransactionCategory, type: TransactionType, notes: String? = nil) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard valid(amount: amount), !title.isEmpty, title.count <= 60, (notes?.count ?? 0) <= 200 else { return false }
        let transaction = Transaction(amount: amount, date: .now, amountTitle: title, category: category, type: type, notes: notes)
        modelContext.insert(transaction)
        do { try modelContext.save(); fetchAll(); return true }
        catch { modelContext.delete(transaction); return false }
    }

    @discardableResult
    func updateTransaction(_ transaction: Transaction, amount: Double, title: String, category: TransactionCategory, type: TransactionType, notes: String?) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard valid(amount: amount), !title.isEmpty, title.count <= 60, (notes?.count ?? 0) <= 200 else { return false }
        transaction.amount = amount
        transaction.amountTitle = title
        transaction.category = category
        transaction.type = type
        transaction.notes = notes
        do { try modelContext.save(); fetchAll(); return true }
        catch { return false }
    }

    @discardableResult
    func duplicateTransaction(_ transaction: Transaction) -> Bool {
        addTransaction(amount: transaction.amount, title: transaction.amountTitle, category: transaction.category, type: transaction.type, notes: transaction.notes)
    }

    @discardableResult
    func deleteTransaction(_ transaction: Transaction) -> DeletedTransaction {
        let snapshot = DeletedTransaction(id: transaction.id, amount: transaction.amount, date: transaction.date, title: transaction.amountTitle, category: transaction.category, type: transaction.type, notes: transaction.notes)
        modelContext.delete(transaction)
        try? modelContext.save()
        fetchAll()
        return snapshot
    }

    @discardableResult
    func restore(_ snapshot: DeletedTransaction) -> Bool {
        let transaction = Transaction(id: snapshot.id, amount: snapshot.amount, date: snapshot.date, amountTitle: snapshot.title, category: snapshot.category, type: snapshot.type, notes: snapshot.notes)
        modelContext.insert(transaction)
        do { try modelContext.save(); fetchAll(); return true }
        catch { modelContext.delete(transaction); return false }
    }

    func ledger(for query: LedgerQuery) -> LedgerResult {
        let calendar = Calendar.current
        let needle = query.searchText.trimmingCharacters(in: .whitespacesAndNewlines).localizedLowercase
        var result = transactions.filter { transaction in
            if query.typeFilter == .income && transaction.type != .income { return false }
            if query.typeFilter == .expense && transaction.type != .expense { return false }
            if let category = query.categoryFilter, transaction.category != category { return false }
            if let range = query.dateRange, !range.contains(transaction.date) { return false }
            if !needle.isEmpty {
                let amount = transaction.amount.formatted(.number.precision(.fractionLength(0...2))).localizedLowercase
                guard transaction.amountTitle.localizedLowercase.contains(needle) || transaction.category.rawValue.localizedLowercase.contains(needle) || amount.contains(needle) else { return false }
            }
            return true
        }
        let ascending = query.sortDirection == .ascending
        result.sort { lhs, rhs in
            switch query.sortField {
            case .date: return ascending ? lhs.date < rhs.date : lhs.date > rhs.date
            case .amount: return ascending ? lhs.amount < rhs.amount : lhs.amount > rhs.amount
            case .category: return ascending ? lhs.category.rawValue < rhs.category.rawValue : lhs.category.rawValue > rhs.category.rawValue
            case .type: return ascending ? lhs.type.rawValue < rhs.type.rawValue : lhs.type.rawValue > rhs.type.rawValue
            }
        }
        let income = result.lazy.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        let expense = result.lazy.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
        var sections: [LedgerDaySection] = []
        if query.sortField == .date {
            var sectionIndex: [Date: Int] = [:]
            for transaction in result {
                let day = calendar.startOfDay(for: transaction.date)
                let delta = transaction.type == .income ? transaction.amount : -transaction.amount
                if let index = sectionIndex[day] {
                    sections[index].transactions.append(transaction)
                    sections[index].dailyNet += delta
                } else {
                    sectionIndex[day] = sections.count
                    sections.append(LedgerDaySection(day: day, transactions: [transaction], dailyNet: delta))
                }
            }
        }
        return LedgerResult(transactions: result, daySections: sections, summary: LedgerSummary(income: income, expense: expense, count: result.count))
    }

    func mostUsedCategories(limit: Int = 3) -> [TransactionCategory] {
        var counts: [TransactionCategory: Int] = [:]
        for transaction in transactions { counts[transaction.category, default: 0] += 1 }
        return counts.keys.sorted { counts[$0, default: 0] > counts[$1, default: 0] }.prefix(max(limit, 0)).map { $0 }
    }

    private func valid(amount: Double) -> Bool { amount.isFinite && amount > 0 && amount < 1_000_000_000 }

    private func recomputeSummary() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: referenceDate)
        let monthStart = calendar.dateInterval(of: .month, for: referenceDate)?.start ?? today
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? today
        let monthDays = calendar.range(of: .day, in: .month, for: referenceDate)?.count ?? 30
        let day = calendar.component(.day, from: referenceDate)
        let daysLeft = max(monthDays - day + 1, 1)
        let weekStart = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        let priorStart = calendar.date(byAdding: .day, value: -13, to: today) ?? today
        var income = 0.0, spent = 0.0, todaySpent = 0.0, weekIncome = 0.0, weekSpent = 0.0, priorIncome = 0.0
        for transaction in transactions {
            let date = transaction.date
            if date >= monthStart && date < nextMonth {
                if transaction.type == .income { income += transaction.amount } else { spent += transaction.amount }
            }
            if calendar.isDate(date, inSameDayAs: referenceDate), transaction.type == .expense { todaySpent += transaction.amount }
            if date >= weekStart && date < (calendar.date(byAdding: .day, value: 1, to: today) ?? today) {
                if transaction.type == .income { weekIncome += transaction.amount } else { weekSpent += transaction.amount }
            } else if date >= priorStart && date < weekStart, transaction.type == .income { priorIncome += transaction.amount }
        }
        let hasBudget = monthlyBudget > 0
        let fraction = hasBudget ? spent / monthlyBudget : 0
        let weeklyTarget = hasBudget ? monthlyBudget / Double(monthDays) * 7 - weekSpent : nil
        homeSummary = HomeSummary(monthlyBudget: monthlyBudget, monthIncome: income, monthSpent: spent, remaining: monthlyBudget - spent, isOverBudget: hasBudget && spent > monthlyBudget, overBudgetAmount: max(spent - monthlyBudget, 0), usedFraction: min(max(fraction, 0), 1), availablePercent: hasBudget ? min(100, max(0, Int(((1 - fraction) * 100).rounded()))) : 0, spentToday: todaySpent, safeToSpendPerDay: hasBudget ? max(monthlyBudget - spent, 0) / Double(daysLeft) : nil, weeklyIncome: weekIncome, weeklyExpense: weekSpent, weeklyIncomeChangePercent: priorIncome > 0 ? (weekIncome - priorIncome) / priorIncome * 100 : nil, weeklyTargetDelta: weeklyTarget, netSavings: income - spent, recent: Array(transactions.prefix(5)), transactionCount: transactions.count)
    }
}
