//
//  ValidationHelper.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation

struct ValidationHelper {
    
    // MARK: - Email Validation
    
    static func isValidEmail(_ email: String) -> Bool {
        return email.isValidEmail
    }
    
    static func validateEmail(_ email: String) -> ValidationResult {
        guard !email.isBlank else {
            return .failure("Email cannot be empty")
        }
        
        guard email.isValidEmail else {
            return .failure("Please enter a valid email address")
        }
        
        return .success
    }
    
    // MARK: - Password Validation
    
    static func validatePassword(_ password: String) -> ValidationResult {
        guard !password.isBlank else {
            return .failure("Password cannot be empty")
        }
        
        guard password.count >= AppConstants.Validation.minPasswordLength else {
            return .failure("Password must be at least \(AppConstants.Validation.minPasswordLength) characters")
        }
        
        guard password.count <= AppConstants.Validation.maxPasswordLength else {
            return .failure("Password must not exceed \(AppConstants.Validation.maxPasswordLength) characters")
        }
        
        return .success
    }
    
    // MARK: - Phone Number Validation
    
    static func isValidPhoneNumber(_ phone: String) -> Bool {
        return phone.isValidPhoneNumber
    }
    
    static func validatePhoneNumber(_ phone: String) -> ValidationResult {
        guard !phone.isBlank else {
            return .failure("Phone number cannot be empty")
        }
        
        let cleanedPhone = phone.withoutSpaces
        
        guard cleanedPhone.count == AppConstants.Validation.phoneNumberLength else {
            return .failure("Phone number must be \(AppConstants.Validation.phoneNumberLength) digits")
        }
        
        guard cleanedPhone.isNumeric else {
            return .failure("Phone number must contain only digits")
        }
        
        return .success
    }
    
    // MARK: - Name Validation
    
    static func validateName(_ name: String) -> ValidationResult {
        guard !name.isBlank else {
            return .failure("Name cannot be empty")
        }
        
        guard name.count >= AppConstants.Validation.minNameLength else {
            return .failure("Name must be at least \(AppConstants.Validation.minNameLength) characters")
        }
        
        guard name.count <= AppConstants.Validation.maxNameLength else {
            return .failure("Name must not exceed \(AppConstants.Validation.maxNameLength) characters")
        }
        
        return .success
    }
    
    // MARK: - Marks Validation
    
    static func validateMarks(_ marks: Double, maxMarks: Double = Double(AppConstants.Grading.maxMarks)) -> ValidationResult {
        guard marks >= 0 else {
            return .failure("Marks cannot be negative")
        }
        
        guard marks <= maxMarks else {
            return .failure("Marks cannot exceed \(maxMarks)")
        }
        
        return .success
    }
    
    // MARK: - Date Validation
    
    static func validateDateOfBirth(_ date: Date) -> ValidationResult {
        let calendar = Calendar.current
        let now = Date()
        
        guard date < now else {
            return .failure("Date of birth cannot be in the future")
        }
        
        let age = calendar.dateComponents([.year], from: date, to: now).year ?? 0
        
        guard age >= 15 else {
            return .failure("Student must be at least 15 years old")
        }
        
        guard age <= 100 else {
            return .failure("Please enter a valid date of birth")
        }
        
        return .success
    }
    
    // MARK: - Generic Required Field
    
    static func validateRequired(_ value: String, fieldName: String) -> ValidationResult {
        guard !value.isBlank else {
            return .failure("\(fieldName) is required")
        }
        return .success
    }
}

// MARK: - Validation Result

enum ValidationResult {
    case success
    case failure(String)
    
    var isValid: Bool {
        switch self {
        case .success:
            return true
        case .failure:
            return false
        }
    }
    
    var errorMessage: String? {
        switch self {
        case .success:
            return nil
        case .failure(let message):
            return message
        }
    }
}
