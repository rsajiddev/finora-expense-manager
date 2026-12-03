//
//  TabbarView.swift
//  Finora
//
//  Created by RaZza on 11/08/2026.
//

import SwiftUI
import SwiftData

struct TabbarView: View {
    @State private var selection = TabSelectionState()
    
    var body: some View {
        ZStack {
            TabView(selection: $selection.selected) {
                HomeView()
                    .tabItem {
                        Label {
                            Text("Home")
                        } icon: {
                            Image("homeIcon")
                                .renderingMode(.template)
                        }
                    }
                    .tag(0)
                
                TransactionView()
                    .tabItem {
                        Label {
                            Text("Transaction")
                        } icon: {
                            Image("transactionIcon")
                                .renderingMode(.template)
                        }
                    }
                    .tag(1)
                
                StatsView()
                    .tabItem {
                        Label {
                            Text("Stats")
                        } icon: {
                            Image("statsIcon")
                                .renderingMode(.template)
                        }
                    }
                    .tag(2)
                
                BillSplitView()
                    .tabItem {
                        Label {
                            Text("Split")
                        } icon: {
                            Image("splitIcon")
                                .renderingMode(.template)
                        }
                    }
                    .tag(3)
                
                ProfileView()
                    .tabItem {
                        Label {
                            Text("Profile")
                        } icon: {
                            Image("profileIcon")
                                .renderingMode(.template)
                        }
                    }
                    .tag(4)
                
            }
            .navigationBarBackButtonHidden(true)
        }
        .environment(selection)
    }
}

#Preview {
    guard let container = try? ModelContainer(
        for: Transaction.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    ) else { return EmptyView() }
    let engine = TransactionEngine(modelContext: container.mainContext)
   return TabbarView()
        .environment(engine)
}
