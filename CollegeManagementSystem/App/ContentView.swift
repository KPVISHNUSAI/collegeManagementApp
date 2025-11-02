//
//  ContentView.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 01/11/25.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var authService = FirebaseAuthService.shared
    
    var body: some View {
        Group {
            if authService.isAuthenticated, let user = authService.currentUser {
                MainTabView(user: user)
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authService.isAuthenticated)
    }
}

#Preview {
    ContentView()
}
