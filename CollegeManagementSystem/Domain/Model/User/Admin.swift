//
//  Admin.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseFirestore

struct Admin: Identifiable, Codable {
    var id: String
    var userId: String  // Reference to users collection
    var employeeId: String
    var department: String
    var designation: String
    var permissions: [AdminPermission]
    var joiningDate: Date
    var isSuperAdmin: Bool
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // MARK: - Initializer
    init(
        id: String = UUID().uuidString,
        userId: String,
        employeeId: String,
        department: String,
        designation: String,
        permissions: [AdminPermission] = [.all],
        joiningDate: Date = Date(),
        isSuperAdmin: Bool = false,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.employeeId = employeeId
        self.department = department
        self.designation = designation
        self.permissions = permissions
        self.joiningDate = joiningDate
        self.isSuperAdmin = isSuperAdmin
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "userId": userId,
            "employeeId": employeeId,
            "department": department,
            "designation": designation,
            "permissions": permissions.map { $0.rawValue },
            "isSuperAdmin": isSuperAdmin,
            "isActive": isActive,
            "joiningDate": Timestamp(date: joiningDate),
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
    }
}

// MARK: - Admin Permissions
enum AdminPermission: String, Codable, CaseIterable {
    case manageUsers = "manage_users"
    case manageCourses = "manage_courses"
    case manageAttendance = "manage_attendance"
    case manageMarks = "manage_marks"
    case viewReports = "view_reports"
    case systemSettings = "system_settings"
    case manageDepartments = "manage_departments"
    case manageFees = "manage_fees"
    case manageLibrary = "manage_library"
    case all = "all"
    
    var displayName: String {
        switch self {
        case .manageUsers: return "Manage Users"
        case .manageCourses: return "Manage Courses"
        case .manageAttendance: return "Manage Attendance"
        case .manageMarks: return "Manage Marks"
        case .viewReports: return "View Reports"
        case .systemSettings: return "System Settings"
        case .manageDepartments: return "Manage Departments"
        case .manageFees: return "Manage Fees"
        case .manageLibrary: return "Manage Library"
        case .all: return "All Permissions"
        }
    }
}
