//
//  InitialSetupView 2.swift
//  Finora
//
//  Created by RaZza on 10/08/2026.
//

import SwiftUI


struct InitialSetupView: View {
    @State private var viewModel = InitialSetupObservable()
    @State private var showingCurrencyPicker = false
    @FocusState private var isNameFieldFocused: Bool

    var onContinue: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.whitePrimary.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    headerSection
                    nameFieldSection
                    currencySection
                }
                .padding(.horizontal, 26)
                .padding(.top, 24)
            }
            .scrollDismissesKeyboard(.interactively)

            bottomButtonArea
        }
        .navigationBarBackButtonHidden(true)
        .fullScreenCover(isPresented: $showingCurrencyPicker) {
            currencyPickerSheet
        }
        .onTapGesture {
            isNameFieldFocused = false
        }
    }

    // MARK: Subviews
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("👋")
                .font(.system(size: 34))
                .padding(.bottom, 14)

            Text("Welcome to FinoraApp")
                .customFont(.poppinsBold, size: .twentySeven)
                .foregroundStyle(Color.blackPrimary)

            Text("Let's get your account ready.")
                .customFont(.poppinsRegular, size: .fourteen)
                .foregroundStyle(Color.blackPrimary.opacity(0.5))
                .padding(.top, 6)
                .padding(.bottom, 30)
        }
    }

    private var nameFieldSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Name")
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(Color.blackPrimary)

            TextField("", text: $viewModel.name, prompt: Text("Enter your name")) // Direct binding
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isNameFieldFocused)
                .customFont(.poppinsRegular, size: .sixteen)
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    Color.textFieldPrimary,
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .tint(Color.blackPrimary)
        }
        .padding(.bottom, 24)
    }

    private var currencySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Currency")
                .customFont(.poppinsSemiBold, size: .fifteen)
                .foregroundStyle(Color.blackPrimary)

            Button {
                isNameFieldFocused = false
                showingCurrencyPicker = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.blackPrimary.opacity(0.08))
                            .frame(width: 42, height: 42)
                        Text(viewModel.selectedCurrency?.symbol ?? "$")
                            .customFont(.poppinsSemiBold, size: .sixteen)
                            .foregroundStyle(Color.blackPrimary)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        if let selected = viewModel.selectedCurrency {
                            Text(selected.code)
                                .customFont(.poppinsSemiBold, size: .sixteen)
                                .foregroundStyle(Color.blackPrimary)
                            Text(selected.name)
                                .customFont(.poppinsRegular, size: .twelve)
                                .foregroundStyle(Color.blackPrimary.opacity(0.5))
                        } else {
                            Text("Select currency")
                                .customFont(.poppinsRegular, size: .sixteen)
                                .foregroundStyle(Color.blackPrimary.opacity(0.5))
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.blackPrimary.opacity(0.5))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Color.textFieldPrimary,
                    in: RoundedRectangle(cornerRadius: 14)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var bottomButtonArea: some View {
        VStack(spacing: 0) {
            AppPrimaryButton(
                title: "Continue",
                textColor: Color.whitePrimary,
                backgroundColor: viewModel.isContinueEnabled
                    ? Color.blackPrimary
                    : Color.blackPrimary.opacity(0.25)
            ) {
                viewModel.saveAndContinue {
                    onContinue()
                }
            }
            .disabled(!viewModel.isContinueEnabled)
            .padding(.horizontal, 26)
            .padding(.bottom, 12)
            .background(Color.whitePrimary)
        }
    }

    private var currencyPickerSheet: some View {
        NavigationStack {
            List {
                SearchBar(text: $viewModel.searchText)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)

                ForEach(viewModel.filteredCurrencies) { currencyOption in
                    Button {
                        viewModel.selectedCurrencyCode = currencyOption.code
                        viewModel.resetSearch()
                        showingCurrencyPicker = false
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.blackPrimary.opacity(0.07))
                                    .frame(width: 42, height: 42)
                                Text(currencyOption.symbol)
                                    .customFont(.poppinsSemiBold, size: .fifteen)
                                    .foregroundStyle(Color.blackPrimary)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(currencyOption.name)
                                    .customFont(.poppinsSemiBold, size: .fifteen)
                                    .foregroundStyle(Color.blackPrimary)
                                Text(currencyOption.code)
                                    .customFont(.poppinsRegular, size: .twelve)
                                    .foregroundStyle(Color.blackPrimary.opacity(0.5))
                            }

                            Spacer()

                            if viewModel.selectedCurrencyCode == currencyOption.code {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.blackPrimary)
                                    .font(.system(size: 20, weight: .semibold))
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.whitePrimary)
            .navigationTitle("Select Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.resetSearch()
                        showingCurrencyPicker = false
                    }
                }
            }
        }
    }
}

// MARK: Reusable Search Bar Component
struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search currency", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

#Preview {
    InitialSetupView(onContinue: {})
}
