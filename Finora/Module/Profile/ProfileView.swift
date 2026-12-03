//
//  ProfileView.swift
//  Finora
//
//  Created by RaZza on 04/08/2026.
//

import SwiftUI

struct ProfileView: View {    
    var body: some View {
        ZStack {
            Color.whitePrimary.ignoresSafeArea()
            
            VStack {
                SharedNavbar(title: "Profile")
                ScrollView(.vertical, showsIndicators: false) {
                    VStack {
                        Text("Profile View")
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
}
