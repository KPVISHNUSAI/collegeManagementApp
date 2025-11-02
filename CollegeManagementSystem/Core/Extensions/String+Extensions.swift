//
//  String+Extensions.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import UIKit

extension String {
    
    // MARK: - Validation
    
    /// Check if string is empty or contains only whitespace
    var isBlank: Bool {
        return trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// Check if string is a valid email
    var isValidEmail: Bool {
        let emailRegex = AppConstants.Validation.emailRegex
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    /// Check if string is a valid phone number
    var isValidPhoneNumber: Bool {
        let phoneRegex = AppConstants.Validation.phoneRegex
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self)
    }
    
    /// Check if string contains only numbers
    var isNumeric: Bool {
        return CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: self))
    }
    
    /// Check if string contains only alphabets
    var isAlphabetic: Bool {
        return range(of: "^[a-zA-Z]*$", options: .regularExpression) != nil
    }
    
    /// Check if string is alphanumeric
    var isAlphanumeric: Bool {
        return range(of: "^[a-zA-Z0-9]*$", options: .regularExpression) != nil
    }
    
    // MARK: - Formatting
    
    /// Remove whitespace from beginning and end
    var trimmed: String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Capitalize first letter
    var capitalizedFirst: String {
        return prefix(1).capitalized + dropFirst()
    }
    
    /// Convert to lowercase
    var lowercased: String {
        return self.lowercased()
    }
    
    /// Convert to uppercase
    var uppercased: String {
        return self.uppercased()
    }
    
    /// Remove all spaces
    var withoutSpaces: String {
        return replacingOccurrences(of: " ", with: "")
    }
    
    /// Convert to title case (e.g., "hello world" -> "Hello World")
    var titleCased: String {
        return self.split(separator: " ")
            .map { $0.capitalized }
            .joined(separator: " ")
    }
    
    // MARK: - Truncation
    
    /// Truncate string to specified length with ellipsis
    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count > length {
            return String(self.prefix(length)) + trailing
        }
        return self
    }
    
    // MARK: - Masking
    
    /// Mask email (e.g., "user@example.com" -> "u***@example.com")
    var maskedEmail: String {
        guard isValidEmail else { return self }
        let components = split(separator: "@")
        guard components.count == 2 else { return self }
        
        let username = String(components[0])
        let domain = String(components[1])
        
        if username.count <= 1 {
            return self
        }
        
        let maskedUsername = username.prefix(1) + String(repeating: "*", count: username.count - 1)
        return "\(maskedUsername)@\(domain)"
    }
    
    /// Mask phone number (e.g., "9876543210" -> "98****3210")
    var maskedPhone: String {
        guard count >= 10 else { return self }
        let start = prefix(2)
        let end = suffix(4)
        return "\(start)****\(end)"
    }
    
    // MARK: - Subscript
    
    /// Safe subscript access
    subscript(safe index: Int) -> Character? {
        guard index >= 0, index < count else { return nil }
        return self[self.index(startIndex, offsetBy: index)]
    }
    
    // MARK: - Contains
    
    /// Check if string contains substring (case insensitive)
    func containsIgnoreCase(_ substring: String) -> Bool {
        return range(of: substring, options: .caseInsensitive) != nil
    }
    
    // MARK: - Conversion
    
    /// Convert to Int
    var toInt: Int? {
        return Int(self)
    }
    
    /// Convert to Double
    var toDouble: Double? {
        return Double(self)
    }
    
    /// Convert to Bool
    var toBool: Bool? {
        switch self.lowercased() {
        case "true", "yes", "1":
            return true
        case "false", "no", "0":
            return false
        default:
            return nil
        }
    }
    
    // MARK: - URL
    
    /// Check if string is valid URL
    var isValidURL: Bool {
        guard let url = URL(string: self) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }
    
    /// Convert to URL
    var toURL: URL? {
        return URL(string: self)
    }
    
    // MARK: - Base64
    
    /// Encode to Base64
    var toBase64: String {
        return Data(self.utf8).base64EncodedString()
    }
    
    /// Decode from Base64
    var fromBase64: String? {
        guard let data = Data(base64Encoded: self) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
