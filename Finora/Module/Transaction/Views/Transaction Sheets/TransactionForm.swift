import SwiftUI
import SwiftData
import UIKit

struct TransactionFormView: View {
    @Environment(TransactionEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss
    let transaction: Transaction?
    @State private var amount = ""
    @State private var title = ""
    @State private var type: TransactionType = .expense
    @State private var category: TransactionCategory?
    @State private var notes = ""
    @State private var showDiscard = false
    @State private var error: String?
    @FocusState private var focusedField: Field?
    @State private var addAnother = false
    private enum Field { case amount, title, notes }
    private var isEditing: Bool { transaction != nil }
    private var amountValue: Double? { Double(amount) }
    private var isValid: Bool { guard let value = amountValue else { return false }; return value.isFinite && value > 0 && value < 1_000_000_000 && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.count <= 60 && notes.count <= 200 && category != nil }
    private var changed: Bool { guard let transaction else { return true }; return amountValue != transaction.amount || title != transaction.amountTitle || type != transaction.type || category != transaction.category || notes != (transaction.notes ?? "") }
    private var dirty: Bool { if transaction != nil { return changed }; return !amount.isEmpty || !title.isEmpty || category != nil || !notes.isEmpty || type != .expense }

    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 20) {
                HStack { Button { close() } label: { Image(systemName: "xmark").frame(width: 44, height: 44) }.accessibilityLabel("Close"); Spacer(); Text(isEditing ? "Edit Transaction" : "Add Transaction").font(.title2.bold()); Spacer(); Color.clear.frame(width: 44, height: 44) }
                section("Amount") {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(UserDefaultsManager.shared.currency).font(.headline).foregroundStyle(Color.blackPrimary.opacity(0.55))
                        ZStack(alignment: .leading) {
                            Text(amount.isEmpty ? "0.00" : amountValue.map { $0.formatted(.number.precision(.fractionLength(0...2))) } ?? amount).font(.system(size: 32, weight: .semibold, design: .rounded).monospacedDigit()).foregroundStyle(Color.blackPrimary)
                            TextField("0.00", text: $amount).keyboardType(.decimalPad).focused($focusedField, equals: .amount).foregroundStyle(.clear).tint(Color.blackPrimary).accessibilityLabel("Transaction amount").accessibilityValue(amount.isEmpty ? "Empty" : amount)
                        }.frame(minWidth: 100, minHeight: 48)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 16))
                }
                section("Title") { TextField("e.g. Groceries", text: $title).textInputAutocapitalization(.sentences).focused($focusedField, equals: .title).padding(14).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14)).onChange(of: title) { _, value in if value.count > 60 { title = String(value.prefix(60)) } } }
                section("Type") { Picker("Type", selection: $type) { Text("Expense").tag(TransactionType.expense); Text("Income").tag(TransactionType.income) }.pickerStyle(.segmented) }
                section(type == .expense ? "Category" : "Source") {
                    let frequent = engine.mostUsedCategories(limit: 3)
                    if engine.transactions.count >= 3 && !frequent.isEmpty { ScrollView(.horizontal, showsIndicators: false) { HStack { ForEach(frequent, id: \.self) { item in Button("\(item.emoji) \(item.rawValue)") { category = item }.buttonStyle(.bordered).tint(category == item ? .blackPrimary : .gray) } } } }
                    CategoryPickerGrid(selectedCategory: $category)
                }
                section("Notes") { TextField("Optional notes", text: $notes, axis: .vertical).lineLimit(3...5).focused($focusedField, equals: .notes).padding(14).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14)).onChange(of: notes) { _, value in if value.count > 200 { notes = String(value.prefix(200)) } } }
                if let error { Text(error).foregroundStyle(Color.expenseColor).font(.footnote).accessibilityAddTraits(.updatesFrequently) }
                Button(isEditing ? "Save Changes" : "Save") { save(addAnother: false) }.buttonStyle(.borderedProminent).tint(.blackPrimary).frame(maxWidth: .infinity, minHeight: 50).disabled(!isValid || !changed)
                if !isEditing { Button("Save & add another") { save(addAnother: true) }.frame(maxWidth: .infinity, minHeight: 44).disabled(!isValid) }
            }.padding(20).padding(.bottom, 20) }
            .background(Color.whitePrimary)
            .interactiveDismissDisabled(dirty)
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focusedField = nil } } }
            .confirmationDialog("Discard changes?", isPresented: $showDiscard, titleVisibility: .visible) { Button("Discard", role: .destructive) { dismiss() }; Button("Keep Editing", role: .cancel) {} }
            .onAppear(perform: populate)
            .onChange(of: amount) { _, value in sanitizeAmount(value) }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View { VStack(alignment: .leading, spacing: 8) { Text(title).font(.subheadline.weight(.semibold)); content() } }
    private func populate() { guard let transaction else { focusedField = .amount; return }; amount = String(transaction.amount); title = transaction.amountTitle; type = transaction.type; category = transaction.category; notes = transaction.notes ?? "" }
    private func close() { if dirty { showDiscard = true } else { dismiss() } }
    private func sanitizeAmount(_ value: String) {
        let normalized = value.replacingOccurrences(of: ",", with: ".")
        let pieces = normalized.split(separator: ".", omittingEmptySubsequences: false)
        let whole = String((pieces.first ?? "").filter(\.isNumber).prefix(9))
        let fraction = pieces.dropFirst().joined().filter(\.isNumber).prefix(2)
        let cleaned = pieces.count > 1 ? whole + "." + fraction : whole
        if cleaned != value { amount = cleaned }
    }
    private func save(addAnother: Bool) {
        guard let amountValue, let selectedCategory = category else { return }
        let success: Bool
        if let transaction { success = engine.updateTransaction(transaction, amount: amountValue, title: title, category: selectedCategory, type: type, notes: notes.isEmpty ? nil : notes) }
        else { success = engine.addTransaction(amount: amountValue, title: title, category: selectedCategory, type: type, notes: notes.isEmpty ? nil : notes) }
        guard success else { error = "Could not save this transaction. Check the amount, title and notes."; return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if addAnother { amount = ""; title = ""; category = nil; notes = ""; error = nil; focusedField = .amount }
        else { dismiss() }
    }
}

#Preview("Add transaction") {
    guard let container = try? ModelContainer(for: Transaction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)) else { return EmptyView() }
    let engine = TransactionEngine(modelContext: container.mainContext)
    return TransactionFormView(transaction: nil).environment(engine).modelContainer(container)
}

#Preview("Edit transaction") {
    guard let container = try? ModelContainer(for: Transaction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)) else { return EmptyView() }
    let transaction = Transaction(amount: 1450, date: .now, amountTitle: "Weekly groceries", category: .food, type: .expense, notes: "Market run")
    container.mainContext.insert(transaction)
    let engine = TransactionEngine(modelContext: container.mainContext)
    return TransactionFormView(transaction: transaction).environment(engine).modelContainer(container)
}
