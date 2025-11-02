//
//  Logger.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import os.log

struct Logger {
    
    private static let subsystem = Bundle.main.bundleIdentifier ?? "CollegeManagement"
    
    // MARK: - Log Categories
    
    public enum Category: String {
        case general = "General"
        case network = "Network"
        case database = "Database"
        case auth = "Authentication"
        case ui = "UI"
        case error = "Error"
    }
    
    // MARK: - Logging Methods
    
    /// Log general information
    static func log(_ message: String, category: Category = .general) {
        guard EnvironmentConfig.enableLogging else { return }
        
        let logger = os.Logger(subsystem: subsystem, category: category.rawValue)
        logger.info("\(message)")
        
        #if DEBUG
        print("[\(category.rawValue)] \(message)")
        #endif
    }
    
    /// Log error
    static func error(_ message: String, error: Error? = nil) {
        let logger = os.Logger(subsystem: subsystem, category: Category.error.rawValue)
        
        if let error = error {
            logger.error("\(message): \(error.localizedDescription)")
            #if DEBUG
            print("❌ [Error] \(message): \(error.localizedDescription)")
            #endif
        } else {
            logger.error("\(message)")
            #if DEBUG
            print("❌ [Error] \(message)")
            #endif
        }
    }
    
    /// Log network request
    static func network(_ message: String) {
        log(message, category: .network)
    }
    
    /// Log database operation
    static func database(_ message: String) {
        log(message, category: .database)
    }
    
    /// Log authentication
    static func auth(_ message: String) {
        log(message, category: .auth)
    }
    
    /// Log UI events
    static func ui(_ message: String) {
        log(message, category: .ui)
    }
}
