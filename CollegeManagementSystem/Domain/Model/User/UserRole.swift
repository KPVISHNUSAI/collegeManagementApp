//
//  UserRole.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation

enum UserRole: String, Codable, CaseIterable {
    case student = "student"
    case professor = "professor"
    case admin = "admin"
    case parent = "parent"
    
    var displayName: String {
        switch self {
        case .student:
            return "Student"
        case .professor:
            return "Professor"
        case .admin:
            return "Admin"
        case .parent:
            return "Parent"
        }
    }
    
    var icon: String {
        switch self {
        case .student:
            return "person.fill"
        case .professor:
            return "person.2.fill"
        case .admin:
            return "shield.fill"
        case .parent:
            return "person.3.fill"
        }
    }
    
    var description: String {
        switch self {
        case .student:
            return "Access to attendance, marks, timetable, and assignments"
        case .professor:
            return "Manage students, upload marks, mark attendance, and send reports"
        case .admin:
            return "Full system access and management capabilities"
        case .parent:
            return "View child's academic progress and attendance"
        }
    }
    
    // MARK: - Permissions
    
    var canManageUsers: Bool {
        return self == .admin
    }
    
    var canMarkAttendance: Bool {
        return self == .professor || self == .admin
    }
    
    var canUploadMarks: Bool {
        return self == .professor || self == .admin
    }
    
    var canViewAllStudents: Bool {
        return self == .professor || self == .admin
    }
    
    var canManageCourses: Bool {
        return self == .admin
    }
    
    var canViewReports: Bool {
        return true // All roles can view reports
    }
    
    var canSendNotifications: Bool {
        return self == .professor || self == .admin
    }
}
