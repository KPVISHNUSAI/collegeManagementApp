//
//  UserManagementViewModel.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import Combine

@MainActor
class UserManagementViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Users Data
    @Published var allUsers: [User] = []
    @Published var filteredUsers: [User] = []
    @Published var selectedUser: User?
    
    // Filters
    @Published var searchText = ""
    @Published var selectedRoleFilter: UserRole?
    @Published var showActiveOnly = false
    @Published var showInactiveOnly = false
    
    // UI States
    @Published var isLoading = false
    @Published var isRefreshing = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var showSuccess = false
    @Published var successMessage: String?
    
    // Sheet/Alert States
    @Published var showCreateUser = false
    @Published var showEditUser = false
    @Published var showDeleteConfirmation = false
    @Published var showUserDetail = false
    @Published var showActivateConfirmation = false
    @Published var showDeactivateConfirmation = false
    
    // Statistics
    @Published var totalUsers = 0
    @Published var totalStudents = 0
    @Published var totalProfessors = 0
    @Published var totalAdmins = 0
    @Published var activeUsers = 0
    @Published var inactiveUsers = 0
    
    // MARK: - Private Properties
    private let userService = UserService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    var hasFilters: Bool {
        return !searchText.isEmpty ||
               selectedRoleFilter != nil ||
               showActiveOnly ||
               showInactiveOnly
    }
    
    var roleFilterOptions: [UserRole?] {
        return [nil] + UserRole.allCases
    }
    
    var displayedUsers: [User] {
        return filteredUsers
    }
    
    // MARK: - Initialization
    
    init() {
        setupSearchDebounce()
        setupFilterObservers()
    }
    
    // MARK: - Setup
    
    private func setupSearchDebounce() {
        // Debounce search to avoid too many filter operations
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func setupFilterObservers() {
        // Observe filter changes
        Publishers.CombineLatest3(
            $selectedRoleFilter,
            $showActiveOnly,
            $showInactiveOnly
        )
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .sink { [weak self] _, _, _ in
            self?.applyFilters()
        }
        .store(in: &cancellables)
    }
    
    // MARK: - Fetch Users
    
    func fetchUsers() async {
        isLoading = true
        errorMessage = nil
        
        do {
            Logger.log("📥 Fetching all users...")
            
            allUsers = try await userService.fetchAllUsers()
            
            Logger.log("✅ Fetched \(allUsers.count) users")
            
            applyFilters()
            calculateStatistics()
            
        } catch {
            Logger.error("❌ Failed to fetch users", error: error)
            errorMessage = "Failed to load users: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
    }
    
    // MARK: - Refresh Users
    
    func refreshUsers() async {
        isRefreshing = true
        await fetchUsers()
        isRefreshing = false
    }
    
    // MARK: - Filter Users
    
    private func applyFilters() {
        var users = allUsers
        
        // Filter by search text
        if !searchText.isEmpty {
            users = users.filter { user in
                user.name.localizedCaseInsensitiveContains(searchText) ||
                user.email.localizedCaseInsensitiveContains(searchText) ||
                (user.phoneNumber?.contains(searchText) ?? false)
            }
        }
        
        // Filter by role
        if let role = selectedRoleFilter {
            users = users.filter { $0.role == role }
        }
        
        // Filter by active status
        if showActiveOnly {
            users = users.filter { $0.isActive }
        } else if showInactiveOnly {
            users = users.filter { !$0.isActive }
        }
        
        filteredUsers = users
        
        Logger.log("🔍 Filtered to \(filteredUsers.count) users")
    }
    
    // MARK: - Clear Filters
    
    func clearFilters() {
        searchText = ""
        selectedRoleFilter = nil
        showActiveOnly = false
        showInactiveOnly = false
    }
    
    // MARK: - Calculate Statistics
    
    private func calculateStatistics() {
        totalUsers = allUsers.count
        totalStudents = allUsers.filter { $0.role == .student }.count
        totalProfessors = allUsers.filter { $0.role == .professor }.count
        totalAdmins = allUsers.filter { $0.role == .admin }.count
        activeUsers = allUsers.filter { $0.isActive }.count
        inactiveUsers = allUsers.filter { !$0.isActive }.count
    }
    
    // MARK: - Select User
    
    func selectUser(_ user: User) {
        selectedUser = user
    }
    
    func deselectUser() {
        selectedUser = nil
    }
    
    // MARK: - Show User Detail
    
    func showDetail(for user: User) {
        selectedUser = user
        showUserDetail = true
    }
    
    // MARK: - Create User
    
    func presentCreateUser() {
        showCreateUser = true
    }
    
    func dismissCreateUser() {
        showCreateUser = false
    }
    
    // MARK: - Edit User
    
    func presentEditUser(for user: User) {
        selectedUser = user
        showEditUser = true
    }
    
    func dismissEditUser() {
        showEditUser = false
        selectedUser = nil
    }
    
    // MARK: - Update User
    
    func updateUser(_ user: User) async {
        isLoading = true
        errorMessage = nil
        
        do {
            Logger.log("📝 Updating user: \(user.name)")
            
            try await userService.updateUser(user)
            
            successMessage = "User updated successfully"
            showSuccess = true
            
            // Refresh users list
            await refreshUsers()
            
            Logger.log("✅ User updated successfully")
            
        } catch {
            Logger.error("❌ Failed to update user", error: error)
            errorMessage = "Failed to update user: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
    }
    
    // MARK: - Activate User
    
    func presentActivateConfirmation(for user: User) {
        selectedUser = user
        showActivateConfirmation = true
    }
    
    func activateUser() async {
        guard let user = selectedUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            Logger.log("✅ Activating user: \(user.name)")
            
            try await userService.setUserActiveStatus(userId: user.id, isActive: true)
            
            successMessage = "\(user.name) has been activated"
            showSuccess = true
            
            // Refresh users list
            await refreshUsers()
            
            Logger.log("✅ User activated successfully")
            
        } catch {
            Logger.error("❌ Failed to activate user", error: error)
            errorMessage = "Failed to activate user: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
        showActivateConfirmation = false
        selectedUser = nil
    }
    
    // MARK: - Deactivate User
    
    func presentDeactivateConfirmation(for user: User) {
        selectedUser = user
        showDeactivateConfirmation = true
    }
    
    func deactivateUser() async {
        guard let user = selectedUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            Logger.log("⏸️ Deactivating user: \(user.name)")
            
            try await userService.setUserActiveStatus(userId: user.id, isActive: false)
            
            successMessage = "\(user.name) has been deactivated"
            showSuccess = true
            
            // Refresh users list
            await refreshUsers()
            
            Logger.log("✅ User deactivated successfully")
            
        } catch {
            Logger.error("❌ Failed to deactivate user", error: error)
            errorMessage = "Failed to deactivate user: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
        showDeactivateConfirmation = false
        selectedUser = nil
    }
    
    // MARK: - Delete User
    
    func presentDeleteConfirmation(for user: User) {
        selectedUser = user
        showDeleteConfirmation = true
    }
    
    func deleteUser() async {
        guard let user = selectedUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            Logger.log("🗑️ Deleting user: \(user.name)")
            
            try await userService.deleteUser(userId: user.id)
            
            successMessage = "\(user.name) has been deleted"
            showSuccess = true
            
            // Remove from local array
            if let index = allUsers.firstIndex(where: { $0.id == user.id }) {
                allUsers.remove(at: index)
            }
            
            applyFilters()
            calculateStatistics()
            
            Logger.log("✅ User deleted successfully")
            
        } catch {
            Logger.error("❌ Failed to delete user", error: error)
            errorMessage = "Failed to delete user: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
        showDeleteConfirmation = false
        selectedUser = nil
    }
    
    // MARK: - Batch Operations
    
    func activateMultipleUsers(_ users: [User]) async {
        isLoading = true
        var successCount = 0
        var failCount = 0
        
        for user in users {
            do {
                try await userService.setUserActiveStatus(userId: user.id, isActive: true)
                successCount += 1
            } catch {
                Logger.error("Failed to activate user: \(user.name)", error: error)
                failCount += 1
            }
        }
        
        if successCount > 0 {
            successMessage = "Activated \(successCount) user(s)"
            showSuccess = true
        }
        
        if failCount > 0 {
            errorMessage = "Failed to activate \(failCount) user(s)"
            showError = true
        }
        
        await refreshUsers()
        isLoading = false
    }
    
    func deactivateMultipleUsers(_ users: [User]) async {
        isLoading = true
        var successCount = 0
        var failCount = 0
        
        for user in users {
            do {
                try await userService.setUserActiveStatus(userId: user.id, isActive: false)
                successCount += 1
            } catch {
                Logger.error("Failed to deactivate user: \(user.name)", error: error)
                failCount += 1
            }
        }
        
        if successCount > 0 {
            successMessage = "Deactivated \(successCount) user(s)"
            showSuccess = true
        }
        
        if failCount > 0 {
            errorMessage = "Failed to deactivate \(failCount) user(s)"
            showError = true
        }
        
        await refreshUsers()
        isLoading = false
    }
    
    // MARK: - Export Users
    
    func exportUsersToCSV() -> String {
        var csv = "Name,Email,Role,Phone,Status,Created At\n"
        
        for user in filteredUsers {
            let row = [
                user.name,
                user.email,
                user.role.displayName,
                user.phoneNumber ?? "N/A",
                user.isActive ? "Active" : "Inactive",
                user.createdAt.displayFormat
            ].joined(separator: ",")
            
            csv += row + "\n"
        }
        
        return csv
    }
    
    // MARK: - Get Role Stats
    
    func getUserCount(for role: UserRole) -> Int {
        return allUsers.filter { $0.role == role }.count
    }
    
    func getActiveCount(for role: UserRole) -> Int {
        return allUsers.filter { $0.role == role && $0.isActive }.count
    }
    
    func getInactiveCount(for role: UserRole) -> Int {
        return allUsers.filter { $0.role == role && !$0.isActive }.count
    }
    
    // MARK: - Sort Users
    
    enum SortOption: String, CaseIterable {
        case nameAsc = "Name (A-Z)"
        case nameDesc = "Name (Z-A)"
        case dateNewest = "Newest First"
        case dateOldest = "Oldest First"
        case roleAsc = "Role (A-Z)"
        case statusActive = "Active First"
        
        var systemImage: String {
            switch self {
            case .nameAsc: return "arrow.up"
            case .nameDesc: return "arrow.down"
            case .dateNewest: return "calendar.badge.clock"
            case .dateOldest: return "calendar"
            case .roleAsc: return "person.2"
            case .statusActive: return "checkmark.circle"
            }
        }
    }
    
    func sortUsers(by option: SortOption) {
        switch option {
        case .nameAsc:
            filteredUsers.sort { $0.name < $1.name }
        case .nameDesc:
            filteredUsers.sort { $0.name > $1.name }
        case .dateNewest:
            filteredUsers.sort { $0.createdAt > $1.createdAt }
        case .dateOldest:
            filteredUsers.sort { $0.createdAt < $1.createdAt }
        case .roleAsc:
            filteredUsers.sort { $0.role.displayName < $1.role.displayName }
        case .statusActive:
            filteredUsers.sort { $0.isActive && !$1.isActive }
        }
        
        Logger.log("🔄 Sorted users by: \(option.rawValue)")
    }
    
    // MARK: - User Created Callback
    
    func userCreated(_ user: User) async {
        successMessage = "User \(user.name) created successfully"
        showSuccess = true
        await refreshUsers()
        dismissCreateUser()
    }
    
    // MARK: - User Updated Callback
    
    func userUpdated(_ user: User) async {
        successMessage = "User \(user.name) updated successfully"
        showSuccess = true
        await refreshUsers()
        dismissEditUser()
    }
}

// MARK: - User List Item Model

struct UserListItem: Identifiable {
    let id: String
    let user: User
    
    var name: String { user.name }
    var email: String { user.email }
    var role: UserRole { user.role }
    var isActive: Bool { user.isActive }
    var phoneNumber: String? { user.phoneNumber }
    var createdAt: Date { user.createdAt }
    
    var statusColor: String {
        return isActive ? "green" : "red"
    }
    
    var statusText: String {
        return isActive ? "Active" : "Inactive"
    }
    
    var roleColor: String {
        switch role {
        case .student: return "blue"
        case .professor: return "green"
        case .admin: return "purple"
        case .parent: return "orange"
        }
    }
}
