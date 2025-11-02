//
//  RegisterViewModel.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import Combine

@MainActor
class RegisterViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var name = ""
    @Published var phoneNumber = ""
    @Published var selectedRole: UserRole = .student
    @Published var dateOfBirth: Date = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @Published var gender = "Male"
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showSuccess = false
    @Published var successMessage: String?
    
    // MARK: - Private Properties
    private let authService = FirebaseAuthService.shared
    
    // MARK: - Computed Properties
    var isFormValid: Bool {
        return !email.isBlank &&
               !password.isBlank &&
               !confirmPassword.isBlank &&
               !name.isBlank &&
               password == confirmPassword
    }
    
    let genderOptions = ["Male", "Female", "Other"]
    
    // MARK: - Sign Up
    
    func signUp() async {
        guard validateSignUpInput() else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await authService.signUp(
                email: email.trimmed,
                password: password,
                name: name.trimmed,
                role: selectedRole,
                phoneNumber: phoneNumber.isBlank ? nil : phoneNumber.trimmed,
                dateOfBirth: dateOfBirth,
                gender: gender
            )
            
            successMessage = "Account created successfully!"
            showSuccess = true
            Logger.auth("Registration successful")
            
            clearFields()
            
        } catch let error as AuthError {
            handleError(error)
        } catch {
            handleError(AuthError.unknownError(error))
        }
        
        isLoading = false
    }
    
    // MARK: - Validation
    
    private func validateSignUpInput() -> Bool {
        // Name validation
        let nameValidation = ValidationHelper.validateName(name.trimmed)
        guard nameValidation.isValid else {
            errorMessage = nameValidation.errorMessage
            showError = true
            return false
        }
        
        // Email validation
        let emailValidation = ValidationHelper.validateEmail(email.trimmed)
        guard emailValidation.isValid else {
            errorMessage = emailValidation.errorMessage
            showError = true
            return false
        }
        
        // Password validation
        let passwordValidation = ValidationHelper.validatePassword(password)
        guard passwordValidation.isValid else {
            errorMessage = passwordValidation.errorMessage
            showError = true
            return false
        }
        
        // Confirm password
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return false
        }
        
        // Phone number validation (if provided)
        if !phoneNumber.isBlank {
            let phoneValidation = ValidationHelper.validatePhoneNumber(phoneNumber.trimmed)
            guard phoneValidation.isValid else {
                errorMessage = phoneValidation.errorMessage
                showError = true
                return false
            }
        }
        
        // Date of birth validation
        let dobValidation = ValidationHelper.validateDateOfBirth(dateOfBirth)
        guard dobValidation.isValid else {
            errorMessage = dobValidation.errorMessage
            showError = true
            return false
        }
        
        return true
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: AuthError) {
        errorMessage = error.errorDescription
        showError = true
        Logger.error("Registration error", error: error)
    }
    
    // MARK: - Helper Methods
    
    private func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
        name = ""
        phoneNumber = ""
        selectedRole = .student
        dateOfBirth = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
        gender = "Male"
    }
}
