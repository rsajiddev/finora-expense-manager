//
//  TransactionForm.swift
//  Finora
//
//  Created by RaZza on 30/08/2026.
//
import SwiftUI
import SwiftData

struct TransactionForm: View {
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
