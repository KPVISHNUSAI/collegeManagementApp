//
//  User.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseFirestore

// MARK: - Base User Protocol

protocol UserProtocol {
    var id: String { get }
    var email: String { get }
    var name: String { get }
    var role: UserRole { get }
    var profileImageURL: String? { get }
    var phoneNumber: String? { get }
    var isActive: Bool { get }
    var createdAt: Date { get }
}

// MARK: - User Model

struct User: Identifiable, Codable, UserProtocol {
    
    @DocumentID private var _id: String?
    var id: String { _id ?? "" }
    var email: String
    var name: String
    var role: UserRole
    var profileImageURL: String?
    var phoneNumber: String?
    var dateOfBirth: Date?
    var gender: String?
    var address: Address?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // Computed property for non-optional id
    var userId: String {
        return id
    }
    
    // Full name formatting
    var fullName: String {
        return name
    }
    
    // Initials for avatar
    var initials: String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }
        return String(initials.prefix(2)).uppercased()
    }
    
    // Age from date of birth
    var age: Int? {
        guard let dob = dateOfBirth else { return nil }
        return dob.age
    }
    
    // Coding keys for Firestore
    enum CodingKeys: String, CodingKey {
        case _id = "id"
        case email
        case name
        case role
        case profileImageURL
        case phoneNumber
        case dateOfBirth
        case gender
        case address
        case isActive
        case createdAt
        case updatedAt
    }
    
    init(_id: String? = nil, email: String, name: String, role: UserRole, profileImageURL: String? = nil, phoneNumber: String? = nil, dateOfBirth: Date? = nil, gender: String? = nil, address: Address? = nil, isActive: Bool, createdAt: Date, updatedAt: Date) {
        self._id = _id
        self.email = email
        self.name = name
        self.role = role
        self.profileImageURL = profileImageURL
        self.phoneNumber = phoneNumber
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.address = address
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Address Model

struct Address: Codable, Equatable {
    var street: String
    var city: String
    var state: String
    var zipCode: String
    var country: String
    
    var fullAddress: String {
        return "\(street), \(city), \(state) \(zipCode), \(country)"
    }
    
    var shortAddress: String {
        return "\(city), \(state)"
    }
}

// MARK: - User Extension for Mock Data

extension User {
    
    static func mock(role: UserRole) -> User {
        return User(
//            _id: UUID().uuidString,
            email: "\(role.rawValue)@example.com",
            name: "Test \(role.displayName)",
            role: role,
            profileImageURL: nil,
            phoneNumber: "9876543210",
            dateOfBirth: Date().addYears(-20),
            gender: "Male",
            address: Address.mock(),
            isActive: true,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}

extension Address {
    
    static func mock() -> Address {
        return Address(
            street: "123 Main Street",
            city: "Bangalore",
            state: "Karnataka",
            zipCode: "560001",
            country: "India"
        )
    }
}
