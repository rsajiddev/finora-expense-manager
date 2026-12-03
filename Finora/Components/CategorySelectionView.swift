import SwiftUI

struct CategoryPickerGrid: View {
    @Binding var selectedCategory: TransactionCategory?

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
            ForEach(TransactionCategory.allCases, id: \.self) { category in
                Button { selectedCategory = category } label: {
                    VStack(spacing: 5) {
                        Text(category.emoji).font(.system(size: 20))
                        Text(category.rawValue).customFont(.poppinsMedium, size: .eleven).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(selectedCategory == category ? Color.whitePrimary : Color.blackPrimary)
                    .frame(maxWidth: .infinity, minHeight: 64)
                    .background(selectedCategory == category ? Color.blackPrimary : Color.textFieldPrimary, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(alignment: .topTrailing) {
                        if selectedCategory == category { Image(systemName: "checkmark.circle.fill").font(.system(size: 13)).padding(5) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(category.rawValue)\(selectedCategory == category ? ", selected" : "")")
                .frame(minHeight: 44)
            }
        }
    }
}

struct CategorySelectionView: View {
    @Binding var selectedCategory: TransactionCategory?
    var body: some View { CategoryPickerGrid(selectedCategory: $selectedCategory) }
}
