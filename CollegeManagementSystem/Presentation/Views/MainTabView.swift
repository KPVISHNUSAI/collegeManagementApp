//
//  MainTabView.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import SwiftUI

struct MainTabView: View {
    
    let user: User
    @StateObject private var authService = FirebaseAuthService.shared
    
    var body: some View {
        TabView {
            // Dashboard
            dashboardView
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
            
            // Profile
            ProfileView(user: user)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
            
            // Settings (with logout)
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(.blue)
    }
    
    @ViewBuilder
    private var dashboardView: some View {
        switch user.role {
        case .student:
            StudentDashboardView()
        case .professor:
            ProfessorDashboardView()
        case .admin:
            AdminDashboardView()
        case .parent:
            ParentDashboardView()
        }
    }
}

// MARK: - Placeholder Dashboard Views

struct StudentDashboardView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "graduationcap.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)
                
                Text("Student Dashboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Coming Soon")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct ProfessorDashboardView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "person.2.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.green)
                
                Text("Professor Dashboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Coming Soon")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct AdminDashboardView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "shield.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.purple)
                
                Text("Admin Dashboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Coming Soon")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct ParentDashboardView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "person.3.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.orange)
                
                Text("Parent Dashboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Coming Soon")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Dashboard")
        }
    }
}

// MARK: - Profile View

struct ProfileView: View {
    let user: User
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        // Profile Image Placeholder
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Text(user.initials)
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            )
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(user.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(user.role.displayName)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 10)
                    }
                    .padding(.vertical, 10)
                }
                
                Section("Personal Information") {
                    InfoRow(label: "Email", value: user.email)
                    if let phone = user.phoneNumber {
                        InfoRow(label: "Phone", value: phone)
                    }
                    if let dob = user.dateOfBirth {
                        InfoRow(label: "Date of Birth", value: dob.displayFormat)
                    }
                    if let gender = user.gender {
                        InfoRow(label: "Gender", value: gender)
                    }
                }
                
                if let address = user.address {
                    Section("Address") {
                        Text(address.fullAddress)
                            .font(.subheadline)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    
    @StateObject private var authService = FirebaseAuthService.shared
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: {
                        showLogoutAlert = true
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                            Text("Logout")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Logout", role: .destructive) {
                    do {
                        try authService.signOut()
                    } catch {
                        Logger.error("Logout failed", error: error)
                    }
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
}

//#Preview {
//    MainTabView()
//}
