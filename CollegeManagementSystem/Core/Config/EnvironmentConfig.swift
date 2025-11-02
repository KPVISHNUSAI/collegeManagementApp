//
//  EnvironmentConfig.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation

enum Environment {
    case development
    case staging
    case production
}

struct EnvironmentConfig {
    
    // MARK: - Current Environment
    static let current: Environment = {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }()
    
    // MARK: - Environment-Specific Configuration
    static var isDebug: Bool {
        return current == .development
    }
    
    static var apiBaseURL: String {
        switch current {
        case .development:
            return "https://dev-api.yourcompany.com"
        case .staging:
            return "https://staging-api.yourcompany.com"
        case .production:
            return "https://api.yourcompany.com"
        }
    }
    
    static var firebaseProjectId: String {
        switch current {
        case .development:
            return "college-mgmt-dev"
        case .staging:
            return "college-mgmt-staging"
        case .production:
            return "college-mgmt-prod"
        }
    }
    
    static var enableLogging: Bool {
        return current != .production
    }
    
    static var enableDetailedErrors: Bool {
        return current == .development
    }
    
    static var cacheDuration: TimeInterval {
        switch current {
        case .development:
            return 300  // 5 minutes
        case .staging:
            return 1800  // 30 minutes
        case .production:
            return 3600  // 1 hour
        }
    }
    
    // MARK: - Feature Toggles per Environment
    static var enableMockData: Bool {
        return current == .development
    }
    
    static var enableNetworkLogging: Bool {
        return current != .production
    }
}
