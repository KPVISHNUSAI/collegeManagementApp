//
//  RegisterView.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import SwiftUI

struct RegisterView: View {
    
    @SwiftUI.Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = RegisterViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        
                        // Header
                        VStack(spacing: 8) {
                            Text("Create Account")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Join our college community")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.top, 30)
                        
                        // Form
                        VStack(spacing: 20) {
                            
                            // Name Field
                            CustomTextField(
                                icon: "person.fill",
                                placeholder: "Full Name",
                                text: $viewModel.name
                            )
                            .textInputAutocapitalization(.words)
                            
                            // Email Field
                            CustomTextField(
                                icon: "envelope.fill",
                                placeholder: "Email",
                                text: $viewModel.email
                            )
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            
                            // Phone Field
                            CustomTextField(
                                icon: "phone.fill",
                                placeholder: "Phone Number (Optional)",
                                text: $viewModel.phoneNumber
                            )
                            .keyboardType(.phonePad)
                            
                            // Role Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Select Role")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                Picker("Role", selection: $viewModel.selectedRole) {
                                    ForEach(UserRole.allCases, id: \.self) { role in
                                        Text(role.displayName).tag(role)
                                    }
                                }
                                .pickerStyle(SegmentedPickerStyle())
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(8)
                                .padding(.horizontal)
                            }
                            
                            // Date of Birth
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date of Birth")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                DatePicker(
                                    "",
                                    selection: $viewModel.dateOfBirth,
                                    in: ...Date(),
                                    displayedComponents: .date
                                )
                                .datePickerStyle(CompactDatePickerStyle())
                                .labelsHidden()
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                            
                            // Gender Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Gender")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                Picker("Gender", selection: $viewModel.gender) {
                                    ForEach(viewModel.genderOptions, id: \.self) { gender in
                                        Text(gender).tag(gender)
                                    }
                                }
                                .pickerStyle(SegmentedPickerStyle())
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(8)
                                .padding(.horizontal)
                            }
                            
                            // Password Field
                            CustomSecureField(
                                icon: "lock.fill",
                                placeholder: "Password",
                                text: $viewModel.password
                            )
                            
                            // Confirm Password Field
                            CustomSecureField(
                                icon: "lock.fill",
                                placeholder: "Confirm Password",
                                text: $viewModel.confirmPassword
                            )
                            
                            // Password Match Indicator
                            if !viewModel.password.isEmpty && !viewModel.confirmPassword.isEmpty {
                                HStack {
                                    Image(systemName: viewModel.password == viewModel.confirmPassword ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(viewModel.password == viewModel.confirmPassword ? .green : .red)
                                    
                                    Text(viewModel.password == viewModel.confirmPassword ? "Passwords match" : "Passwords don't match")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal)
                            }
                            
                            // Register Button
                            Button(action: {
                                Task {
                                    await viewModel.signUp()
                                }
                            }) {
                                HStack {
                                    if viewModel.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                                    } else {
                                        Text("Create Account")
                                            .fontWeight(.semibold)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    viewModel.isFormValid
                                        ? Color.white
                                        : Color.white.opacity(0.5)
                                )
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                            }
                            .disabled(!viewModel.isFormValid || viewModel.isLoading)
                            .padding(.top, 10)
                            .padding(.horizontal)
                            
                        }
                        .padding(.horizontal, 10)
                        
                        Spacer(minLength: 30)
                    }
                }
            }
            .navigationBarItems(
                leading: Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.white)
                }
            )
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
            .alert("Success", isPresented: $viewModel.showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text(viewModel.successMessage ?? "Account created successfully!")
            }
        }
    }
}

// MARK: - Preview


#Preview {
    RegisterView()
}
