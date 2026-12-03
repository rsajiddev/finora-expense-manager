//
//  TransactionRecordView.swift
//  Divvy
//
//  Created by RaZza on 04/08/2026.
//

import SwiftUI
import SwiftData

struct TransactionRecordView: View {
    @Environment(\.theme) private var theme
    @Query private var expense: [Transaction]
    @Environment(\.modelContext) private var modelContext
    @State private var showAddExpense: Bool = false

    // Temporary sample data for UI preview / empty state
    private var sampleExpenses: [Transaction] {
        [
            Transaction(amount: 120.5, date: Date(), amountTitle: "Groceries", category: .other, type: .expense)
        ]
    }

    var body: some View {
        NavigationView {
            ZStack {
                theme.screenBackground.ignoresSafeArea()

                // Show real data if available, otherwise show sample placeholders
                List {
                    ForEach(sampleExpenses, id: \.self) { item in
                        ExpenseRow(title: item.amountTitle, category: item.category.emoji, date: item.date, amount: item.amount, theme: theme, type: item.type)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .fullScreenCover(isPresented: $showAddExpense) {
                ExpenseFormView()
            }
            .navigationBarBackButtonHidden(true)
            .navigationTitle(Text("Expense"))
            .navigationBarTitleDisplayMode(.automatic)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image("plusIcon")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(theme.textSeondaryColor)
                            .frame(width: 22, height: 22)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // TODO: sorting action
                    } label: {
                        Image("sortingIcon")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(theme.textSeondaryColor)
                            .frame(width: 22, height: 22)
                    }
                }
            }
        }
    }
}

#Preview {
    TransactionRecordView()
//    ExpenseFormView()
}

fileprivate let expenseDateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.dateStyle = .medium
    df.timeStyle = .short
    return df
}()

struct ExpenseRow: View {
    let title: String
    let category: String
    let date: Date
    let amount: Double
    let theme: Theme
    let type: TransactionType

    var body: some View {
        HStack(spacing: 12) {
            // Leading category badge
            ZStack {
                theme.primaryIconBack.opacity(0.4)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(String(category.prefix(1)).uppercased())
                    .foregroundStyle(theme.primaryIconColor)
                    .padding(8)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .customFont(.poppinsMedium, size: .twenty)
                    .foregroundStyle(theme.textSeondaryColor)
                    .lineLimit(1)
                
                Text(expenseDateFormatter.string(from: date))
                    .customFont(.poppinsRegular, size: .eleven)
                    .foregroundStyle(theme.textSeondaryColor)
            }
            Spacer()

            Text(amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                .customFont(.poppinsMedium, size: .twentyTwo)
                .foregroundStyle(type == .expense ? theme.expenseColor : theme.incomeColor)
        }
    }
}

struct ExpenseFormView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Query private var expense: [Transaction]
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationView {
            ScrollView {
                ZStack {
                    VStack {
                        AppPrimaryButton(title: "Add Expense", textColor: theme.primaryIconColor, backgroundColor: theme.primaryIconBack, action: {
                            addExpense()
                        })
                    }
                }
                .navigationTitle(Text("Expense Form"))
                .navigationBarTitleDisplayMode(.automatic)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image("crossIcon")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(theme.textSeondaryColor)
                        }
                        
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func addExpense() {
        let expense = Transaction(amount: 20.0, date: Date(), amountTitle: "Collge", category: .entertainment, type: .expense)
        modelContext.insert(expense)
    }
}
