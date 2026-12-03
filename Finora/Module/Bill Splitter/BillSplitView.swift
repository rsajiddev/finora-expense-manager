//
//  BillSplitView.swift
//  Finora
//

import SwiftUI
import SwiftData

struct BillSplitView: View {
    @Environment(TransactionEngine.self) private var engine

    @State private var amount = ""
    @State private var description = ""
    @State private var totalPersons = ""
    @State private var selectedTip: Double = 0
    @State private var selectedTaxPercent: Double = 0
    @State private var selectedDiscountPercent: Double = 0
    @State private var category: TransactionCategory? = nil
    @State private var showConfirmation = false


    private var personsCount: Int { Int(totalPersons) ?? 0 }
    private var billAmount: Double { Double(amount) ?? 0 }
    private var finalTotal: Double { max(billAmount + selectedTip, 0) }
    private var amountPerPerson: Double {
        personsCount > 0 ? finalTotal / Double(personsCount) : 0
    }

    private var isClearDisabled: Bool {
        amount.isEmpty && description.isEmpty && totalPersons.isEmpty
            && selectedTip == 0 && selectedTaxPercent == 0 && selectedDiscountPercent == 0
            && category == nil
    }

    private var isAddToRecordDisabled: Bool {
        billAmount <= 0 || personsCount < 2 || category == nil
    }

    private var addToRecordHint: String? {
        guard isAddToRecordDisabled else { return nil }
        if billAmount <= 0 { return "Enter a bill amount to continue" }
        if personsCount < 2 { return "Add at least 2 people to split with" }
        if category == nil { return "Select a category" }
        return nil
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.whitePrimary.ignoresSafeArea()
            
            VStack {
                SharedNavbar(title: "Bill Splitter")
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        headerSection
                        textFieldSection
                        categorySection
                        Spacer()
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 120)
                }
            }
            confirmationBanner
        }
    }

    // MARK Amount entry
    private var headerSection: some View {
        VStack {
            Text("ENTER AMOUNT")
                .customFont(.poppinsMedium, size: .fifteen)
                .tracking(1)
                .foregroundStyle(Color.blackPrimary.opacity(0.5))

            HStack(spacing: 8) {
                TextField("", text: $amount, prompt: Text("Total bill (e.g, 200)"))
                    .keyboardType(.decimalPad)
                    .customFont(.poppinsRegular, size: .eighteen)
                    .foregroundStyle(Color.blackPrimary)
                    .tint(Color.blackPrimary)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 56)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.blackPrimary.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.blackPrimary.opacity(0.08), lineWidth: 1.5)
                    )
            )
            .padding(.horizontal, 20)
        }
    }

    private var textFieldSection: some View {
        VStack {
            textFieldArea(title: "Description", placeholder: "Dinner with friends", text: $description)

            textFieldArea(title: "Total persons", placeholder: "Total persons (e.g, 5)", text: $totalPersons, keyboard: .numberPad)
        }
    }

    private func textFieldArea(title: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(Color.blackPrimary)

            TextField("", text: text, prompt: Text(placeholder))
                .keyboardType(keyboard)
                .customFont(.poppinsRegular, size: .sixteen)
                .foregroundStyle(Color.blackPrimary)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.blackPrimary.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.blackPrimary.opacity(0.08), lineWidth: 1.5)
                        )
                )

                .tint(.red)
        }
        .padding(.horizontal, 16)
    }

    // MARK: Category
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(.red)

            CategorySelectionView(selectedCategory: $category)
        }
        .padding(.horizontal, 16)
    }

    /// The single most important figure on this screen — this exact
    /// amount is what gets written to the transaction record.
    private var yourShareCard: some View {
        VStack(spacing: 6) {
            Text("YOUR SHARE")
                .customFont(.poppinsMedium, size: .eleven)
                .tracking(1)
                .foregroundStyle(Color.whitePrimary.opacity(0.75))

            Text(amountPerPerson.formatted(.currency(code: UserDefaultsManager.shared.currency)))
                .customFont(.poppinsSemiBold, size: .thirty)
                .foregroundStyle(Color.whitePrimary)
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.2), value: amountPerPerson)

            Text("This is what gets added to your transactions")
                .customFont(.poppinsRegular, size: .eleven)
                .foregroundStyle(Color.whitePrimary.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 20)
        .background(
            LinearGradient(
                colors: [.red, .green.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var receiptHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "doc.text.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.red)
            Text("Bill Receipt")
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(.red)
            Spacer()
        }
    }

    private var totalRow: some View {
        HStack {
            Text("Grand Total")
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(.red)
            Spacer()
            Text(finalTotal.formatted(.currency(code: UserDefaultsManager.shared.currency)))
                .customFont(.poppinsSemiBold, size: .sixteen)
                .foregroundStyle(.red)
        }
        .padding(.top, 6)
    }

    private func summaryRowIcon(title: String, value: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.red.opacity(0.8))
                .frame(width: 22)
            Text(title)
                .customFont(.poppinsSemiBold, size: .fourteen)
                .foregroundStyle(.red)
            Spacer()
            Text(value)
                .customFont(.poppinsRegular, size: .sixteen)
                .foregroundStyle(.red.opacity(0.7))
        }
        .padding(.vertical, 6)
    }

    // MARK: Floating action bar
    private var floatingActionBar: some View {
        VStack(spacing: 8) {
            if let addToRecordHint {
                Text(addToRecordHint)
                    .customFont(.poppinsRegular, size: .eleven)
                    .foregroundStyle(.red.opacity(0.5))
            }

            HStack(spacing: 12) {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { resetFields() }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.red)
                        .frame(width: 46, height: 46)
                        .background(.red.opacity(0.08), in: .circle)
                }
                .disabled(isClearDisabled)
                .opacity(isClearDisabled ? 0.4 : 1)
                .accessibilityLabel("Clear all fields")

                AppPrimaryButton(
                    title: "Add to Record",
                    textColor: .red,
                    backgroundColor: .green,
                    action: addToRecord
                )
                .disabled(isAddToRecordDisabled)
                .opacity(isAddToRecordDisabled ? 0.4 : 1)
                .animation(.easeInOut(duration: 0.2), value: isAddToRecordDisabled)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(.ultraThinMaterial)
        .overlay(Divider().opacity(0.1), alignment: .top)
        .shadow(color: Color.blackPrimary.opacity(0.12), radius: 16, x: 0, y: -4)
    }

    // MARK: Confirmation banner
    private var confirmationBanner: some View {
        Group {
            if showConfirmation {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.red)
                    Text("Added to your transactions")
                        .customFont(.poppinsMedium, size: .thirteen)
                        .foregroundStyle(.red)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial, in: Capsule())
                .shadow(color: Color.blackPrimary.opacity(0.1), radius: 10, y: 4)
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    // MARK: Actions
    private func addToRecord() {
        guard let category, !isAddToRecordDisabled else { return }

        let trimmedTitle = description.trimmingCharacters(in: .whitespacesAndNewlines)
        let success = engine.addTransaction(
            amount: amountPerPerson,
            title: trimmedTitle.isEmpty ? "Bill Split" : trimmedTitle,
            category: category,
            type: .expense
        )
        guard success else { return }

        withAnimation { showConfirmation = true }
        resetFields()

        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation { showConfirmation = false }
        }
    }

    private func resetFields() {
        amount = ""
        description = ""
        totalPersons = ""
        selectedTip = 0
        selectedTaxPercent = 0
        selectedDiscountPercent = 0
        category = nil
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Transaction.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let engine = TransactionEngine(modelContext: container.mainContext)
    
    BillSplitView()
        .environment(engine)
}


