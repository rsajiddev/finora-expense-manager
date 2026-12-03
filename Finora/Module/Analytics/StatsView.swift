//
//  InsightsView.swift
//  Finora
//
//  Created by RaZza on 10/08/2026.
//

import SwiftUI

struct StatsView: View {
    var body: some View {
        ZStack {
            Color.whitePrimary.ignoresSafeArea()
            VStack {
                SharedNavbar(title: "Statistics")
                ScrollView {
                    VStack {
                        Text("Statistics View")
                    }
                }
            }
        }
    }
}

#Preview {
    StatsView()
}
