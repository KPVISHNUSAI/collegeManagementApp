//
//  AppConstants.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation

struct AppConstants {
    
    // MARK: - App Information
    struct App {
        static let name = "College Management System"
        static let version = "1.0.0"
        static let bundleId = "com.yourcompany.collegemanagement"
    }
    
    // MARK: - UserDefaults Keys
    struct UserDefaults {
        static let isLoggedIn = "isLoggedIn"
        static let userRole = "userRole"
        static let userId = "userId"
        static let userEmail = "userEmail"
        static let userName = "userName"
        static let fcmToken = "fcmToken"
        static let lastSyncTime = "lastSyncTime"
        static let isFirstLaunch = "isFirstLaunch"
        static let selectedLanguage = "selectedLanguage"
        static let themeMode = "themeMode"
    }
    
    // MARK: - Notification Names
    struct Notification {
        static let userLoggedIn = NSNotification.Name("userLoggedIn")
        static let userLoggedOut = NSNotification.Name("userLoggedOut")
        static let userProfileUpdated = NSNotification.Name("userProfileUpdated")
        static let attendanceMarked = NSNotification.Name("attendanceMarked")
        static let marksUploaded = NSNotification.Name("marksUploaded")
        static let newAnnouncement = NSNotification.Name("newAnnouncement")
        static let syncCompleted = NSNotification.Name("syncCompleted")
    }
    
    // MARK: - Date Formats
    struct DateFormat {
        static let standard = "yyyy-MM-dd"
        static let display = "MMM dd, yyyy"
        static let time = "HH:mm"
        static let displayTime = "h:mm a"
        static let fullDateTime = "MMM dd, yyyy 'at' h:mm a"
        static let iso8601 = "yyyy-MM-dd'T'HH:mm:ssZ"
        static let dayMonth = "dd MMM"
        static let monthYear = "MMM yyyy"
    }
    
    // MARK: - Validation Rules
    struct Validation {
        static let minPasswordLength = 6
        static let maxPasswordLength = 20
        static let phoneNumberLength = 10
        static let minNameLength = 2
        static let maxNameLength = 50
        static let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        static let phoneRegex = "^[0-9]{10}$"
    }
    
    // MARK: - Pagination
    struct Pagination {
        static let defaultPageSize = 20
        static let maxPageSize = 100
        static let studentsPerPage = 30
        static let marksPerPage = 50
    }
    
    // MARK: - Attendance
    struct Attendance {
        static let minimumPercentageRequired = 75.0
        static let warningPercentage = 80.0
        static let criticalPercentage = 75.0
    }
    
    // MARK: - Grading
    struct Grading {
        static let maxMarks = 100
        static let passingMarks = 40
        
        enum GradeScale: String {
            case aPlus = "A+"
            case a = "A"
            case bPlus = "B+"
            case b = "B"
            case cPlus = "C+"
            case c = "C"
            case d = "D"
            case f = "F"
            
            static func grade(for percentage: Double) -> String {
                switch percentage {
                case 90...100: return GradeScale.aPlus.rawValue
                case 80..<90: return GradeScale.a.rawValue
                case 70..<80: return GradeScale.bPlus.rawValue
                case 60..<70: return GradeScale.b.rawValue
                case 50..<60: return GradeScale.cPlus.rawValue
                case 40..<50: return GradeScale.c.rawValue
                case 33..<40: return GradeScale.d.rawValue
                default: return GradeScale.f.rawValue
                }
            }
        }
    }
    
    // MARK: - File Storage
    struct Storage {
        static let profileImagesFolder = "profile_images"
        static let assignmentsFolder = "assignments"
        static let submissionsFolder = "submissions"
        static let documentsFolder = "documents"
        static let reportsFolder = "reports"
        
        static let maxImageSize: Int64 = 5 * 1024 * 1024  // 5 MB
        static let maxDocumentSize: Int64 = 10 * 1024 * 1024  // 10 MB
        
        static let allowedImageTypes = ["jpg", "jpeg", "png", "heic"]
        static let allowedDocumentTypes = ["pdf", "doc", "docx", "xls", "xlsx"]
    }
    
    // MARK: - UI Constants
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let smallCornerRadius: CGFloat = 8
        static let cardPadding: CGFloat = 16
        static let standardSpacing: CGFloat = 16
        static let smallSpacing: CGFloat = 8
        static let largeSpacing: CGFloat = 24
        
        static let buttonHeight: CGFloat = 50
        static let textFieldHeight: CGFloat = 50
        static let iconSize: CGFloat = 24
        static let profileImageSize: CGFloat = 100
        
        static let animationDuration: Double = 0.3
    }
    
    // MARK: - Error Messages
    struct ErrorMessages {
        static let networkError = "No internet connection. Please check your network."
        static let genericError = "Something went wrong. Please try again."
        static let authenticationError = "Authentication failed. Please login again."
        static let permissionDenied = "You don't have permission to perform this action."
        static let invalidInput = "Please check your input and try again."
        static let dataNotFound = "Requested data not found."
        static let sessionExpired = "Your session has expired. Please login again."
    }
    
    // MARK: - API Configuration (if using Cloud Functions)
    struct API {
        static let baseURL = "https://YOUR_REGION-YOUR_PROJECT_ID.cloudfunctions.net"
        static let timeout: TimeInterval = 30
        static let retryCount = 3
    }
    
    // MARK: - Cache Configuration
    struct Cache {
        static let userCacheExpiry: TimeInterval = 3600  // 1 hour
        static let dataCacheExpiry: TimeInterval = 1800  // 30 minutes
        static let imageCacheExpiry: TimeInterval = 86400  // 24 hours
    }
    
    // MARK: - Feature Flags
    struct FeatureFlags {
        static let enableOfflineMode = true
        static let enablePushNotifications = true
        static let enableAnalytics = true
        static let enableCrashReporting = true
        static let enableBiometricAuth = false
        static let enableDarkMode = true
        static let enableMultiLanguage = false
    }
    
    // MARK: - Time Slots (for Timetable)
    struct TimeSlots {
        static let startTime = "09:00"
        static let endTime = "17:00"
        static let slotDuration = 60  // minutes
        static let breakDuration = 15  // minutes
    }
    
    // MARK: - Academic Calendar
    struct AcademicCalendar {
        static let semestersPerYear = 2
        static let weeksPerSemester = 18
        static let workingDaysPerWeek = 6
    }
}
