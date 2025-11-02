//
//  ForgotPasswordView.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//


import SwiftUI

struct ForgotPasswordView: View {
    
    @SwiftUI.Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    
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
                
                VStack(spacing: 30) {
                    
                    Spacer()
                    
                    // Icon
                    Image(systemName: "key.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.white)
                    
                    // Title and Description
                    VStack(spacing: 10) {
                        Text("Forgot Password?")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Enter your email address and we'll send you a link to reset your password")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                    
                    // Email Field
                    CustomTextField(
                        icon: "envelope.fill",
                        placeholder: "Email",
                        text: $viewModel.email
                    )
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .padding(.top, 20)
                    
                    // Send Button
                    Button(action: {
                        Task {
                            await viewModel.sendPasswordResetEmail()
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            } else {
                                Text("Send Reset Link")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            !viewModel.email.isBlank
                                ? Color.white
                                : Color.white.opacity(0.5)
                        )
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                    }
                    .disabled(viewModel.email.isBlank || viewModel.isLoading)
                    .padding(.horizontal, 30)
                    
                    Spacer()
                    Spacer()
                }
            }
            .navigationBarItems(
                leading: Button(action: { dismiss() }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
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
                Text(viewModel.successMessage ?? "Password reset email sent!")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ForgotPasswordView()
}
