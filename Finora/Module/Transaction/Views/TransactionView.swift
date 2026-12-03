import SwiftUI
import SwiftData

@Observable @MainActor final class TabSelectionState { var selected = 0 }

struct TransactionView: View {
    @Environment(TransactionEngine.self) private var engine
    @State private var query = LedgerQuery()
    @State private var searchDraft = ""
    @State private var path: [UUID] = []
    @State private var editing: Transaction?
    @State private var adding = false
    @State private var undoSnapshot: DeletedTransaction?
    @State private var toastTitle = ""
    @State private var showCategoryPicker = false
    @State private var showDatePicker = false
    @State private var dateStart = Calendar.current.startOfDay(for: .now)
    @State private var dateEnd = Calendar.current.startOfDay(for: .now)
    @State private var showSort = false
    @State private var debounceTask: Task<Void, Never>?

    private var result: LedgerResult { engine.ledger(for: query) }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottomTrailing) {
                Color.homeBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    titleHeader
                    controls
                    summaryStrip
                    if engine.transactions.isEmpty { emptyAll }
                    else if result.transactions.isEmpty { emptyFiltered }
                    else { ledgerList }
                }
                addButton.padding(.trailing, 20).padding(.bottom, 18)
                if undoSnapshot != nil { undoToast }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: UUID.self) { id in
                if let transaction = engine.transactions.first(where: { $0.id == id }) {
                    TransactionDetailView(transaction: transaction) { snapshot in
                        showUndo(snapshot)
                        if !path.isEmpty { path.removeLast() }
                    }
                }
            }
            .sheet(isPresented: $adding) { TransactionFormView(transaction: nil).environment(engine) }
            .sheet(item: $editing) { transaction in TransactionFormView(transaction: transaction).environment(engine) }
            .sheet(isPresented: $showCategoryPicker) {
                PickerSheet(title: "Category") {
                    CategoryPickerGrid(selectedCategory: Binding(get: { query.categoryFilter }, set: { query.categoryFilter = $0; showCategoryPicker = false }))
                }
            }
            .sheet(isPresented: $showDatePicker) { dateRangeSheet }
            .confirmationDialog("Sort transactions", isPresented: $showSort, titleVisibility: .visible) {
                ForEach(LedgerSortField.allCases) { field in
                    Button("\(field.rawValue.capitalized) · \(query.sortDirection == .ascending ? "Ascending" : "Descending")") { query.sortField = field }
                }
                Button(query.sortDirection == .ascending ? "Descending" : "Ascending") { query.sortDirection = query.sortDirection == .ascending ? .descending : .ascending }
            }
            .onChange(of: searchDraft) { _, value in
                debounceTask?.cancel()
                debounceTask = Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(250))
                    guard !Task.isCancelled else { return }
                    query.searchText = value
                }
            }
        }
    }

    private var titleHeader: some View {
        HStack { Text("Transactions").font(.largeTitle.bold()); Spacer(); Button { showSort = true } label: { Image(systemName: "arrow.up.arrow.down").frame(width: 44, height: 44) }.accessibilityLabel("Sort") }
            .padding(.horizontal, 20).padding(.top, 8)
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) { Image(systemName: "magnifyingglass"); TextField("Search by title, category, amount…", text: $searchDraft).textInputAutocapitalization(.never).autocorrectionDisabled(); if !searchDraft.isEmpty { Button { searchDraft = "" } label: { Image(systemName: "xmark.circle.fill") } } }
                .padding(12).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14)).padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LedgerTypeFilter.allCases) { filter in chip(filter.rawValue.capitalized, selected: query.typeFilter == filter) { query.typeFilter = filter } }
                    chip(query.categoryFilter?.rawValue ?? "Category", selected: query.categoryFilter != nil) { showCategoryPicker = true }
                    chip(query.dateRange == nil ? "Date range" : "Date range ✓", selected: query.dateRange != nil) { showDatePicker = true }
                    if hasFilters { chip("Clear", selected: false) { clearFilters() } }
                }.padding(.horizontal, 16)
            }
        }.padding(.top, 10)
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).font(.subheadline.weight(.medium)).foregroundStyle(selected ? Color.whitePrimary : Color.blackPrimary).padding(.horizontal, 14).frame(minHeight: 42).background(selected ? Color.blackPrimary : Color.homeCardSurface, in: Capsule()) }
            .buttonStyle(.plain)
    }

    private var hasFilters: Bool { !searchDraft.isEmpty || query.typeFilter != .all || query.categoryFilter != nil || query.dateRange != nil }
    private func clearFilters() { searchDraft = ""; query.searchText = ""; query.typeFilter = .all; query.categoryFilter = nil; query.dateRange = nil }

    private var summaryStrip: some View {
        HStack(spacing: 8) {
            summaryValue("Income", result.summary.income, .incomeColor)
            summaryValue("Expense", result.summary.expense, .expenseColor)
            VStack(alignment: .leading, spacing: 4) { Text("COUNT").font(.caption2.weight(.semibold)); Text("\(result.summary.count)").font(.headline.monospacedDigit()) }.frame(maxWidth: .infinity, alignment: .leading).padding(12).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14))
        }.padding(16).cardSurface().padding(.horizontal, 16).padding(.top, 12)
    }

    private func summaryValue(_ label: String, _ amount: Double, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(label.uppercased()).font(.caption2.weight(.semibold)); Text("\(label == "Income" ? "+" : "−")\(UserDefaultsManager.shared.currency) \(amount.formatted(.number.precision(.fractionLength(0...2))))").font(.subheadline.bold().monospacedDigit()).lineLimit(1).minimumScaleFactor(0.7).foregroundStyle(color) }.frame(maxWidth: .infinity, alignment: .leading).padding(12).background(Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14))
    }

    private var ledgerList: some View {
        List {
            if query.sortField == .date {
                ForEach(result.daySections) { section in
                    Section { ForEach(section.transactions, id: \.persistentModelID) { transaction in row(transaction) } } header: { dayHeader(section) }.listSectionSeparator(.hidden)
                }
            } else {
                ForEach(result.transactions, id: \.persistentModelID) { transaction in row(transaction) }
            }
        }
        .listStyle(.plain).scrollContentBackground(.hidden).listRowSeparator(.hidden).listRowBackground(Color.clear)
    }

    private func row(_ transaction: Transaction) -> some View {
        TransactionRow(transaction: transaction)
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            .swipeActions(edge: .trailing) { Button(role: .destructive) { showUndo(engine.deleteTransaction(transaction)) } label: { Label("Delete", systemImage: "trash") } }
            .swipeActions(edge: .leading) { Button { editing = transaction } label: { Label("Edit", systemImage: "pencil") }.tint(.warningColor) }
            .onTapGesture { path.append(transaction.id) }
    }

    private func dayHeader(_ section: LedgerDaySection) -> some View {
        let label: String
        if Calendar.current.isDateInToday(section.day) { label = "Today" }
        else if Calendar.current.isDateInYesterday(section.day) { label = "Yesterday" }
        else { label = section.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)) }
        return HStack { Text(label); Spacer(); Text("Daily net: \(section.dailyNet >= 0 ? "+" : "−")\(UserDefaultsManager.shared.currency) \(abs(section.dailyNet).formatted(.number.precision(.fractionLength(0...2))))").foregroundStyle(section.dailyNet >= 0 ? Color.incomeColor : Color.expenseColor) }.font(.subheadline.weight(.semibold)).textCase(nil).padding(.top, 8)
    }

    private var emptyAll: some View { emptyContent(icon: "tray", title: "No transactions yet", actionTitle: "Add your first transaction", action: { adding = true }) }
    private var emptyFiltered: some View { emptyContent(icon: "magnifyingglass", title: "No matching transactions", actionTitle: "Clear filters", action: clearFilters) }
    private func emptyContent(icon: String, title: String, actionTitle: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 14) { Spacer(); Image(systemName: icon).font(.system(size: 36)).foregroundStyle(Color.blackPrimary.opacity(0.5)); Text(title).font(.headline); Button(actionTitle, action: action).buttonStyle(.borderedProminent).tint(.blackPrimary); Spacer() }.frame(maxWidth: .infinity)
    }

    private var addButton: some View { Button { adding = true } label: { Image(systemName: "plus").font(.system(size: 24, weight: .semibold)).foregroundStyle(Color.whitePrimary).frame(width: 56, height: 56).background(Color.blackPrimary, in: Circle()) }.accessibilityLabel("Add transaction").shadow(radius: 8) }

    private func showUndo(_ snapshot: DeletedTransaction) {
        undoSnapshot = snapshot; toastTitle = snapshot.title
        Task { @MainActor in try? await Task.sleep(for: .seconds(4)); if undoSnapshot?.id == snapshot.id { undoSnapshot = nil } }
    }

    private var undoToast: some View {
        HStack { Text("Deleted ‘\(toastTitle)’").lineLimit(1); Spacer(minLength: 8); Button("Undo") { if let snapshot = undoSnapshot { _ = engine.restore(snapshot) }; undoSnapshot = nil }.frame(minWidth: 44, minHeight: 44) }
            .padding(12).background(Color.blackPrimary, in: Capsule()).foregroundStyle(Color.whitePrimary).padding(.horizontal, 16).padding(.bottom, 8).accessibilityElement(children: .contain).accessibilityAddTraits(.updatesFrequently)
//            .accessibilityAnnouncement("Deleted \(toastTitle). Undo available.")
    }

    private var dateRangeSheet: some View {
        NavigationStack { Form {
            Section("Presets") {
                Button("This week") { setRange(start: Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now, end: .now) }
                Button("This month") { setRange(start: Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now, end: .now) }
                Button("Last month") { let prev = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now; setRange(start: Calendar.current.dateInterval(of: .month, for: prev)?.start ?? prev, end: Calendar.current.dateInterval(of: .month, for: prev)?.end ?? prev) }
            }
            Section("Custom range") { DatePicker("Start", selection: $dateStart, displayedComponents: .date); DatePicker("End", selection: $dateEnd, in: dateStart..., displayedComponents: .date); Button("Apply") { setRange(start: dateStart, end: dateEnd) } }
            if query.dateRange != nil { Button("Clear date range", role: .destructive) { query.dateRange = nil; showDatePicker = false } }
        }.navigationTitle("Date range").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { showDatePicker = false } } } }
    }
    private func setRange(start: Date, end: Date) { let endDay = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: end)) ?? end; query.dateRange = DateInterval(start: start, end: endDay); showDatePicker = false }
}

struct TransactionRow: View {
    let transaction: Transaction
    private var income: Bool { transaction.type == .income }
    var body: some View {
        HStack(spacing: 12) {
            Text(transaction.category.emoji).font(.system(size: 21)).frame(width: 54, height: 54).background((income ? Color.homeIncomeAccent : Color.homeExpenseAccent).opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 3) { Text(transaction.amountTitle).font(.headline).lineLimit(1); Text("\(transaction.category.rawValue) · \(transaction.date.formatted(.dateTime.day().month(.abbreviated)))").font(.subheadline).foregroundStyle(Color.blackPrimary.opacity(0.62)).lineLimit(1) }
            Spacer(minLength: 4)
            Text("\(income ? "+" : "−")\(UserDefaultsManager.shared.currency) \(transaction.amount.formatted(.number.precision(.fractionLength(0...2))))").font(.subheadline.weight(.semibold).monospacedDigit()).foregroundStyle(income ? Color.incomeColor : Color.expenseColor).lineLimit(1).minimumScaleFactor(0.6)
        }.padding(14).cardSurface().accessibilityElement(children: .ignore).accessibilityLabel("\(income ? "Income" : "Expense"), \(transaction.amountTitle), \(transaction.category.rawValue), \(transaction.date.formatted(date: .complete, time: .omitted)), \(income ? "plus" : "minus") \(transaction.amount.formatted(.number.precision(.fractionLength(0...2)))) \(UserDefaultsManager.shared.currency)")
    }
}

private struct PickerSheet<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @Environment(\.dismiss) private var dismiss
    var body: some View { NavigationStack { ScrollView { content.padding() }.navigationTitle(title).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } } } }
}

struct TransactionDetailView: View {
    @Environment(TransactionEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss
    let transaction: Transaction
    let onDelete: (DeletedTransaction) -> Void
    @State private var showDeleteConfirmation = false
    @State private var showEdit = false
    @State private var showDuplicateError = false
    private var income: Bool { transaction.type == .income }
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 20) {
            Text("\(income ? "+" : "−")\(UserDefaultsManager.shared.currency) \(transaction.amount.formatted(.number.precision(.fractionLength(0...2))))").font(.largeTitle.bold().monospacedDigit()).foregroundStyle(income ? Color.incomeColor : Color.expenseColor).frame(maxWidth: .infinity, alignment: .leading)
            Label(income ? "Income" : "Expense", systemImage: income ? "arrow.down.left" : "arrow.up.right").padding(10).background((income ? Color.incomeColor : Color.expenseColor).opacity(0.12), in: Capsule())
            detail("Title", transaction.amountTitle); detail("Category", "\(transaction.category.emoji) \(transaction.category.rawValue)"); detail("Date", transaction.date.formatted(date: .complete, time: .shortened))
            if let notes = transaction.notes, !notes.isEmpty { detail("Notes", notes) }
            Button { showEdit = true } label: { Label("Edit", systemImage: "pencil").frame(maxWidth: .infinity, minHeight: 48) }.buttonStyle(.bordered)
            Button { if !engine.duplicateTransaction(transaction) { showDuplicateError = true } } label: { Label("Duplicate", systemImage: "plus.square.on.square").frame(maxWidth: .infinity, minHeight: 48) }.buttonStyle(.bordered)
            Button(role: .destructive) { showDeleteConfirmation = true } label: { Label("Delete", systemImage: "trash").frame(maxWidth: .infinity, minHeight: 48) }.buttonStyle(.bordered)
        }.padding(20) }.background(Color.homeBackground).navigationTitle("Transaction").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showEdit) { TransactionFormView(transaction: transaction).environment(engine) }
            .confirmationDialog("Delete this transaction?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) { Button("Delete", role: .destructive) { onDelete(engine.deleteTransaction(transaction)) } }
            .alert("Could not duplicate transaction", isPresented: $showDuplicateError) { Button("OK", role: .cancel) {} }
    }
    private func detail(_ label: String, _ value: String) -> some View { VStack(alignment: .leading, spacing: 4) { Text(label).font(.caption).foregroundStyle(Color.blackPrimary.opacity(0.6)); Text(value).font(.body) }.frame(maxWidth: .infinity, alignment: .leading).padding(14).cardSurface() }
}

#Preview {
    guard let container = try? ModelContainer(for: Transaction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)) else { return EmptyView() }
    let engine = TransactionEngine(modelContext: container.mainContext)
    return TransactionView().environment(engine)
}
