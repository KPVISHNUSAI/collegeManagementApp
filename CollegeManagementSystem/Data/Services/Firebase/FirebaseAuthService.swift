//
//  FirebaseAuthService.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class FirebaseAuthService: ObservableObject {
    
    // MARK: - Singleton
    static let shared = FirebaseAuthService()
    
    // MARK: - Published Properties
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    
    // MARK: - Private Properties
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    private var userListener: ListenerRegistration?
    
    // MARK: - Initialization
    
    private init() {
        registerAuthStateHandler()
    }
    
    deinit {
        if let handle = authStateHandle {
            auth.removeStateDidChangeListener(handle)
        }
        userListener?.remove()
    }
    
    // MARK: - Auth State Management
    
    private func registerAuthStateHandler() {
        authStateHandle = auth.addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                Logger.auth("User logged in: \(user.uid)")
                Task {
                    do {
                        try await self.fetchUserData(userId: user.uid)
                    } catch {
                        Logger.auth("Failed to fetch user data: \(error)")
                    }
                }
            } else {
                Logger.auth("User logged out")
                DispatchQueue.main.async {
                    self.currentUser = nil
                    self.isAuthenticated = false
                    self.clearUserDefaults()
                }
            }
        }
    }
    
    // MARK: - Sign Up (COMPLETELY REWRITTEN - WORKING VERSION)
    
    func signUp(
        email: String,
        password: String,
        name: String,
        role: UserRole,
        phoneNumber: String? = nil,
        dateOfBirth: Date? = nil,
        gender: String? = nil,
        address: Address? = nil
    ) async throws -> User {
        
        print("🔐 [AUTH] Starting sign up for: \(email)")
        
        // Validate input
        let emailValidation = ValidationHelper.validateEmail(email)
        guard emailValidation.isValid else {
            print("❌ [AUTH] Email validation failed")
            throw AuthError.validationFailed(emailValidation.errorMessage ?? "Invalid email")
        }
        
        let passwordValidation = ValidationHelper.validatePassword(password)
        guard passwordValidation.isValid else {
            print("❌ [AUTH] Password validation failed")
            throw AuthError.validationFailed(passwordValidation.errorMessage ?? "Invalid password")
        }
        
        let nameValidation = ValidationHelper.validateName(name)
        guard nameValidation.isValid else {
            print("❌ [AUTH] Name validation failed")
            throw AuthError.validationFailed(nameValidation.errorMessage ?? "Invalid name")
        }
        
        do {
            // STEP 1: Create Firebase Auth user
            print("📝 [AUTH] Step 1: Creating Firebase Auth user...")
            
            let authResult: AuthDataResult
            do {
                authResult = try await auth.createUser(withEmail: email, password: password)
                print("✅ [AUTH] Auth user created successfully: \(authResult.user.uid)")
            } catch let authError as NSError {
                print("❌ [AUTH] Failed to create auth user")
                print("   Error Code: \(authError.code)")
                print("   Error Domain: \(authError.domain)")
                print("   Error Description: \(authError.localizedDescription)")
                print("   Error Info: \(authError.userInfo)")
                throw mapFirebaseError(authError)
            }
            
            let userId = authResult.user.uid
            
            // STEP 2: Prepare user data dictionary
            print("📦 [AUTH] Step 2: Preparing user data...")
            
            var userData: [String: Any] = [
                "id": userId,
                "email": email,
                "name": name,
                "role": role.rawValue,
                "isActive": true,
                "createdAt": Timestamp(date: Date()),
                "updatedAt": Timestamp(date: Date())
            ]
            
            // Add optional fields
            if let phoneNumber = phoneNumber, !phoneNumber.isEmpty {
                userData["phoneNumber"] = phoneNumber
            }
            
            if let dateOfBirth = dateOfBirth {
                userData["dateOfBirth"] = Timestamp(date: dateOfBirth)
            }
            
            if let gender = gender {
                userData["gender"] = gender
            }
            
            if let address = address {
                userData["address"] = [
                    "street": address.street,
                    "city": address.city,
                    "state": address.state,
                    "zipCode": address.zipCode,
                    "country": address.country
                ]
            }
            
            print("✅ [AUTH] User data prepared with \(userData.keys.count) fields")
            
            // STEP 3: Save to Firestore
            print("💾 [AUTH] Step 3: Saving to Firestore...")
            
            do {
                try await db.collection(FirestoreCollections.users)
                    .document(userId)
                    .setData(userData)
                
                print("✅ [AUTH] User document saved to Firestore")
                
            } catch let firestoreError as NSError {
                print("❌ [AUTH] Firestore save failed")
                print("   Error Code: \(firestoreError.code)")
                print("   Error Domain: \(firestoreError.domain)")
                print("   Error Description: \(firestoreError.localizedDescription)")
                print("   Error Info: \(firestoreError.userInfo)")
                
                // Cleanup: Delete the auth user
                print("🗑️ [AUTH] Cleaning up - deleting auth user...")
                try? await authResult.user.delete()
                
                throw AuthError.firestoreError(firestoreError.localizedDescription)
            }
            
            // STEP 4: Create User object
            print("🏗️ [AUTH] Step 4: Creating User object...")
            
            let newUser = User(
                _id: userId,
                email: email,
                name: name,
                role: role,
                profileImageURL: nil,
                phoneNumber: phoneNumber,
                dateOfBirth: dateOfBirth,
                gender: gender,
                address: address,
                isActive: true,
                createdAt: Date(),
                updatedAt: Date()
            )
            
            // STEP 5: Update app state
            print("📱 [AUTH] Step 5: Updating app state...")
            
            await MainActor.run {
                self.currentUser = newUser
                self.isAuthenticated = true
                self.saveUserDefaults(user: newUser)
            }
            
            // STEP 6: Post notification
            NotificationCenter.default.post(
                name: AppConstants.Notification.userLoggedIn,
                object: newUser
            )
            
            print("🎉 [AUTH] ✅✅✅ Sign up completed successfully!")
            return newUser
            
        } catch {
            print("❌ [AUTH] Sign up failed with unexpected error:")
            print("   \(error)")
            
            if let authError = error as? AuthError {
                throw authError
            } else {
                throw AuthError.unknownError(error)
            }
        }
    }
    
    // MARK: - Sign In
    
    func signIn(email: String, password: String) async throws -> User {
        
        Logger.auth("Attempting sign in for: \(email)")
        
        // Validate input
        let emailValidation = ValidationHelper.validateEmail(email)
        guard emailValidation.isValid else {
            throw AuthError.validationFailed(emailValidation.errorMessage ?? "Invalid email")
        }
        
        guard !password.isBlank else {
            throw AuthError.validationFailed("Password cannot be empty")
        }
        
        do {
            // Sign in with Firebase Auth
            let authResult = try await auth.signIn(withEmail: email, password: password)
            let userId = authResult.user.uid
            
            Logger.auth("User signed in: \(userId)")
            
            // Fetch user data
            return try await fetchUserData(userId: userId)
            
        } catch let error as NSError {
            Logger.error("Sign in failed", error: error)
            throw mapFirebaseError(error)
        }
    }
    
    // MARK: - Sign Out
    
    func signOut() throws {
        Logger.auth("Signing out user")
        
        try auth.signOut()
        
        DispatchQueue.main.async {
            self.currentUser = nil
            self.isAuthenticated = false
            self.clearUserDefaults()
        }
        
        userListener?.remove()
        userListener = nil
        
        NotificationCenter.default.post(name: AppConstants.Notification.userLoggedOut, object: nil)
    }
    
    // MARK: - Password Reset
    
    func sendPasswordResetEmail(to email: String) async throws {
        Logger.auth("Sending password reset email to: \(email)")
        
        let emailValidation = ValidationHelper.validateEmail(email)
        guard emailValidation.isValid else {
            throw AuthError.validationFailed(emailValidation.errorMessage ?? "Invalid email")
        }
        
        try await auth.sendPasswordReset(withEmail: email)
        Logger.auth("Password reset email sent successfully")
    }
    
    // MARK: - Fetch User Data
    
    @discardableResult
    private func fetchUserData(userId: String) async throws -> User {
        Logger.auth("Fetching user data for: \(userId)")
        
        let document = try await db.collection(FirestoreCollections.users)
            .document(userId)
            .getDocument()
        
        guard document.exists else {
            throw AuthError.userNotFound
        }
        
        guard let data = document.data() else {
            throw AuthError.userNotFound
        }
        
        // Manual parsing
        let user = User(
            _id: data["id"] as? String ?? userId,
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
        
        guard user.isActive else {
            try auth.signOut()
            throw AuthError.accountDeactivated
        }
        
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            self.saveUserDefaults(user: user)
        }
        
        setupUserListener(userId: userId)
        
        Logger.auth("User data fetched successfully")
        return user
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
    
    // MARK: - Real-time User Updates
    
    private func setupUserListener(userId: String) {
        userListener?.remove()
        
        userListener = db.collection(FirestoreCollections.users)
            .document(userId)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    Logger.error("Error listening to user updates", error: error)
                    return
                }
                
                guard let snapshot = snapshot, snapshot.exists else {
                    Logger.auth("User document deleted")
                    try? self.signOut()
                    return
                }
                
                guard let data = snapshot.data() else { return }
                
                let user = User(
                    _id: data["id"] as? String ?? userId,
                    email: data["email"] as? String ?? "",
                    name: data["name"] as? String ?? "",
                    role: UserRole(rawValue: data["role"] as? String ?? "student") ?? .student,
                    profileImageURL: data["profileImageURL"] as? String,
                    phoneNumber: data["phoneNumber"] as? String,
                    dateOfBirth: (data["dateOfBirth"] as? Timestamp)?.dateValue(),
                    gender: data["gender"] as? String,
                    address: self.parseAddress(from: data["address"]),
                    isActive: data["isActive"] as? Bool ?? true,
                    createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
                    updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
                )
                
                DispatchQueue.main.async {
                    self.currentUser = user
                    self.saveUserDefaults(user: user)
                }
                
                NotificationCenter.default.post(
                    name: AppConstants.Notification.userProfileUpdated,
                    object: user
                )
                
                Logger.auth("User data updated in real-time")
            }
    }
    
    // MARK: - Update User Profile
    
    func updateUserProfile(
        name: String? = nil,
        phoneNumber: String? = nil,
        dateOfBirth: Date? = nil,
        gender: String? = nil,
        address: Address? = nil,
        profileImageURL: String? = nil
    ) async throws {
        
        guard let userId = currentUser?.id else {
            throw AuthError.userNotFound
        }
        
        Logger.auth("Updating user profile")
        
        var updateData: [String: Any] = ["updatedAt": Timestamp(date: Date())]
        
        if let name = name {
            let validation = ValidationHelper.validateName(name)
            guard validation.isValid else {
                throw AuthError.validationFailed(validation.errorMessage ?? "Invalid name")
            }
            updateData["name"] = name
        }
        
        if let phoneNumber = phoneNumber {
            let validation = ValidationHelper.validatePhoneNumber(phoneNumber)
            guard validation.isValid else {
                throw AuthError.validationFailed(validation.errorMessage ?? "Invalid phone number")
            }
            updateData["phoneNumber"] = phoneNumber
        }
        
        if let dateOfBirth = dateOfBirth {
            updateData["dateOfBirth"] = Timestamp(date: dateOfBirth)
        }
        
        if let gender = gender {
            updateData["gender"] = gender
        }
        
        if let address = address {
            updateData["address"] = [
                "street": address.street,
                "city": address.city,
                "state": address.state,
                "zipCode": address.zipCode,
                "country": address.country
            ]
        }
        
        if let profileImageURL = profileImageURL {
            updateData["profileImageURL"] = profileImageURL
        }
        
        try await db.collection(FirestoreCollections.users)
            .document(userId)
            .updateData(updateData)
        
        Logger.auth("User profile updated successfully")
    }
    
    // MARK: - User Defaults Management
    
    private func saveUserDefaults(user: User) {
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: AppConstants.UserDefaults.isLoggedIn)
        defaults.set(user.userId, forKey: AppConstants.UserDefaults.userId)
        defaults.set(user.email, forKey: AppConstants.UserDefaults.userEmail)
        defaults.set(user.name, forKey: AppConstants.UserDefaults.userName)
        defaults.set(user.role.rawValue, forKey: AppConstants.UserDefaults.userRole)
    }
    
    private func clearUserDefaults() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: AppConstants.UserDefaults.isLoggedIn)
        defaults.removeObject(forKey: AppConstants.UserDefaults.userId)
        defaults.removeObject(forKey: AppConstants.UserDefaults.userEmail)
        defaults.removeObject(forKey: AppConstants.UserDefaults.userName)
        defaults.removeObject(forKey: AppConstants.UserDefaults.userRole)
    }
    
    // MARK: - Error Mapping
    
    private func mapFirebaseError(_ error: NSError) -> AuthError {
        let code = AuthErrorCode(_bridgedNSError: error)?.code
        
        switch code {
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .invalidEmail:
            return .invalidEmail
        case .networkError:
            return .networkError
        case .operationNotAllowed:
            return .operationNotAllowed
        case .wrongPassword:
            return .wrongPassword
        case .userNotFound:
            return .userNotFound
        default:
            return .unknownError(error)
        }
    }
}

// MARK: - Auth Errors

enum AuthError: LocalizedError {
    case validationFailed(String)
    case userNotFound
    case accountDeactivated
    case emailAlreadyInUse
    case weakPassword
    case wrongPassword
    case invalidEmail
    case networkError
    case operationNotAllowed
    case firestoreError(String)
    case unknownError(Error)
    
    var errorDescription: String? {
        switch self {
        case .validationFailed(let message):
            return message
        case .userNotFound:
            return "User account not found. Please sign up first."
        case .accountDeactivated:
            return "Your account has been deactivated. Please contact admin."
        case .emailAlreadyInUse:
            return "This email is already registered. Please sign in or use a different email."
        case .weakPassword:
            return "Password is too weak. Please use at least 6 characters."
        case .wrongPassword:
            return "Incorrect password. Please try again."
        case .invalidEmail:
            return "Invalid email address. Please check and try again."
        case .networkError:
            return "Network error. Please check your internet connection."
        case .operationNotAllowed:
            return "Email/Password sign-in is not enabled. Please contact support."
        case .firestoreError(let message):
            return "Database error: \(message)"
        case .unknownError(let error):
            return "An error occurred: \(error.localizedDescription)"
        }
    }
}
