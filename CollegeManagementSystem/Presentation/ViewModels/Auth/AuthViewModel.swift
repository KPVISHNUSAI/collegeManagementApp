// Presentation/ViewModels/Auth/AuthViewModel.swift

import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showSuccess = false
    @Published var successMessage: String?
    
    // MARK: - Private Properties
    private let authService = FirebaseAuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    var isFormValid: Bool {
        return !email.isBlank && !password.isBlank
    }
    
    // MARK: - Sign In
    
    func signIn() async {
        guard validateLoginInput() else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await authService.signIn(email: email.trimmed, password: password)
            Logger.auth("Login successful")
            clearFields()
        } catch {
            // Handle any error (AuthError or others)
            if let authError = error as? AuthError {
                handleError(authError)
            } else {
                handleError(AuthError.unknownError(error))
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Forgot Password
    
    func sendPasswordResetEmail() async {
        guard validateEmail() else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.sendPasswordResetEmail(to: email.trimmed)
            successMessage = "Password reset email sent! Please check your inbox."
            showSuccess = true
            Logger.auth("Password reset email sent")
        } catch {
            // Handle any error (AuthError or others)
            if let authError = error as? AuthError {
                handleError(authError)
            } else {
                handleError(AuthError.unknownError(error))
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Out
    
    func signOut() {
        do {
            try authService.signOut()
            clearFields()
        } catch {
            errorMessage = "Failed to sign out. Please try again."
            showError = true
        }
    }
    
    // MARK: - Validation
    
    private func validateLoginInput() -> Bool {
        // Email validation
        guard validateEmail() else { return false }
        
        // Password validation
        guard !password.isBlank else {
            errorMessage = "Please enter your password"
            showError = true
            return false
        }
        
        return true
    }
    
    private func validateEmail() -> Bool {
        guard !email.isBlank else {
            errorMessage = "Please enter your email"
            showError = true
            return false
        }
        
        let emailValidation = ValidationHelper.validateEmail(email.trimmed)
        guard emailValidation.isValid else {
            errorMessage = emailValidation.errorMessage
            showError = true
            return false
        }
        
        return true
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: AuthError) {
        errorMessage = error.errorDescription
        showError = true
        Logger.error("Auth error", error: error)
    }
    
    // MARK: - Helper Methods
    
    private func clearFields() {
        email = ""
        password = ""
    }
}
