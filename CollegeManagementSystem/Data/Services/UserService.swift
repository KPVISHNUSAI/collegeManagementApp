//
//  UserService.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//


import Foundation
import FirebaseFirestore

class UserService {
    
    static let shared = UserService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Fetch All Users
    
    func fetchAllUsers() async throws -> [User] {
        Logger.log("📥 Fetching all users...")
        
        let snapshot = try await db.collection(FirestoreCollections.users)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let users = try snapshot.documents.compactMap { doc -> User? in
            let data = doc.data()
            return User(
                _id: data["id"] as? String ?? doc.documentID,
                email: data["email"] as? String ?? "",
                name: data["name"] as? String ?? "",
                role: UserRole(rawValue: data["role"] as? String ?? "student") ?? .student,
                profileImageURL: data["profileImageURL"] as? String,
                phoneNumber: data["phoneNumber"] as? String,
                dateOfBirth: (data["dateOfBirth"] as? Timestamp)?.dateValue(),
                gender: data["gender"] as? String,
                address: parseAddress(from: data["address"]),
                isActive: data["isActive"] as? Bool ?? true,
                createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
                updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            )
        }
        
        Logger.log("✅ Fetched \(users.count) users")
        return users
    }
    
    // MARK: - Fetch Users by Role
    
    func fetchUsers(byRole role: UserRole) async throws -> [User] {
        Logger.log("📥 Fetching users with role: \(role.rawValue)")
        
        let snapshot = try await db.collection(FirestoreCollections.users)
            .whereField("role", isEqualTo: role.rawValue)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let users = try snapshot.documents.compactMap { doc -> User? in
            let data = doc.data()
            return User(
                _id: data["id"] as? String ?? doc.documentID,
                email: data["email"] as? String ?? "",
                name: data["name"] as? String ?? "",
                role: role,
                profileImageURL: data["profileImageURL"] as? String,
                phoneNumber: data["phoneNumber"] as? String,
                dateOfBirth: (data["dateOfBirth"] as? Timestamp)?.dateValue(),
                gender: data["gender"] as? String,
                address: parseAddress(from: data["address"]),
                isActive: data["isActive"] as? Bool ?? true,
                createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
                updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            )
        }
        
        Logger.log("✅ Fetched \(users.count) \(role.rawValue)s")
        return users
    }
    
    // MARK: - Search Users
    
    func searchUsers(query: String) async throws -> [User] {
        Logger.log("🔍 Searching users with query: \(query)")
        
        // Note: Firestore doesn't support full-text search
        // For production, consider using Algolia or Firebase Extensions
        // For now, we'll fetch all and filter locally
        
        let allUsers = try await fetchAllUsers()
        
        let filtered = allUsers.filter { user in
            user.name.localizedCaseInsensitiveContains(query) ||
            user.email.localizedCaseInsensitiveContains(query)
        }
        
        Logger.log("✅ Found \(filtered.count) users matching query")
        return filtered
    }
    
    // MARK: - Update User
    
    func updateUser(_ user: User) async throws {
        Logger.log("📝 Updating user: \(user.id)")
        
        var userData = user.toDictionary()
        userData["updatedAt"] = Timestamp(date: Date())
        
        try await db.collection(FirestoreCollections.users)
            .document(user.id)
            .setData(userData, merge: true)
        
        Logger.log("✅ User updated successfully")
    }
    
    // MARK: - Activate/Deactivate User
    
    func setUserActiveStatus(userId: String, isActive: Bool) async throws {
        Logger.log("🔄 Setting user \(userId) active status to: \(isActive)")
        
        try await db.collection(FirestoreCollections.users)
            .document(userId)
            .updateData([
                "isActive": isActive,
                "updatedAt": Timestamp(date: Date())
            ])
        
        Logger.log("✅ User active status updated")
    }
    
    // MARK: - Delete User
    
    func deleteUser(userId: String) async throws {
        Logger.log("🗑️ Deleting user: \(userId)")
        
        // Delete user document
        try await db.collection(FirestoreCollections.users)
            .document(userId)
            .delete()
        
        // TODO: Also delete related data (student/professor/admin profiles)
        // TODO: Also delete from Firebase Auth
        
        Logger.log("✅ User deleted successfully")
    }
    
    // MARK: - Create Student Profile
    
    func createStudentProfile(_ student: Student) async throws {
        Logger.log("📝 Creating student profile for user: \(student.userId)")
        
        try await db.collection(FirestoreCollections.students)
            .document(student.id)
            .setData(student.toDictionary())
        
        Logger.log("✅ Student profile created")
    }
    
    // MARK: - Create Professor Profile
    
    func createProfessorProfile(_ professor: Professor) async throws {
        Logger.log("📝 Creating professor profile for user: \(professor.userId)")
        
        try await db.collection(FirestoreCollections.professors)
            .document(professor.id)
            .setData(professor.toDictionary())
        
        Logger.log("✅ Professor profile created")
    }
    
    // MARK: - Create Admin Profile
    
    func createAdminProfile(_ admin: Admin) async throws {
        Logger.log("📝 Creating admin profile for user: \(admin.userId)")
        
        try await db.collection(FirestoreCollections.admins)
            .document(admin.id)
            .setData(admin.toDictionary())
        
        Logger.log("✅ Admin profile created")
    }
    
    // MARK: - Fetch Student Profile
    
    func fetchStudentProfile(userId: String) async throws -> Student? {
        let snapshot = try await db.collection(FirestoreCollections.students)
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        guard let doc = snapshot.documents.first else { return nil }
        return try doc.data(as: Student.self)
    }
    
    // MARK: - Fetch Professor Profile
    
    func fetchProfessorProfile(userId: String) async throws -> Professor? {
        let snapshot = try await db.collection(FirestoreCollections.professors)
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        guard let doc = snapshot.documents.first else { return nil }
        return try doc.data(as: Professor.self)
    }
    
    // MARK: - Fetch Admin Profile
    
    func fetchAdminProfile(userId: String) async throws -> Admin? {
        let snapshot = try await db.collection(FirestoreCollections.admins)
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        guard let doc = snapshot.documents.first else { return nil }
        return try doc.data(as: Admin.self)
    }
    
    // MARK: - Helper: Parse Address
    
    private func parseAddress(from data: Any?) -> Address? {
        guard let addressDict = data as? [String: Any] else { return nil }
        
        return Address(
            street: addressDict["street"] as? String ?? "",
            city: addressDict["city"] as? String ?? "",
            state: addressDict["state"] as? String ?? "",
            zipCode: addressDict["zipCode"] as? String ?? "",
            country: addressDict["country"] as? String ?? ""
        )
    }
}

// MARK: - User Extension for Dictionary Conversion

extension User {
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "email": email,
            "name": name,
            "role": role.rawValue,
            "isActive": isActive,
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
        
        if let profileImageURL = profileImageURL {
            dict["profileImageURL"] = profileImageURL
        }
        
        if let phoneNumber = phoneNumber {
            dict["phoneNumber"] = phoneNumber
        }
        
        if let dateOfBirth = dateOfBirth {
            dict["dateOfBirth"] = Timestamp(date: dateOfBirth)
        }
        
        if let gender = gender {
            dict["gender"] = gender
        }
        
        if let address = address {
            dict["address"] = [
                "street": address.street,
                "city": address.city,
                "state": address.state,
                "zipCode": address.zipCode,
                "country": address.country
            ]
        }
        
        return dict
    }
}
