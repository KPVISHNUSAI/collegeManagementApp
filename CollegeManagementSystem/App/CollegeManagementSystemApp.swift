//
//  CollegeManagementSystemApp.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 01/11/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        // Configure Firebase
        FirebaseApp.configure()
        Logger.log("🚀 App Launched - Firebase Configured")
        
        // Diagnostic checks
        performFirebaseDiagnostics()
        
        return true
    }
    
    private func performFirebaseDiagnostics() {
        // Check Firebase App
        if let app = FirebaseApp.app() {
            Logger.log("✅ Firebase App: \(app.name)")
            Logger.log("✅ Project ID: \(app.options.projectID ?? "N/A")")
            Logger.log("✅ Bundle ID: \(app.options.bundleID ?? "N/A")")
        } else {
            Logger.error("❌ Firebase App is nil!")
        }
        
        // Check Auth
        let auth = Auth.auth()
        Logger.log("✅ Auth instance created")
        
        // Check Firestore
        let db = Firestore.firestore()
        Logger.log("✅ Firestore instance created")
        Logger.log("✅ Firestore settings: \(db.settings)")
        
        // Check GoogleService-Info.plist
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") {
            Logger.log("✅ GoogleService-Info.plist found at: \(path)")
            
            if let dict = NSDictionary(contentsOfFile: path) {
                Logger.log("✅ Plist contents loaded")
                Logger.log("   API_KEY: \(dict["API_KEY"] != nil ? "Present" : "Missing")")
                Logger.log("   PROJECT_ID: \(dict["PROJECT_ID"] as? String ?? "Missing")")
                Logger.log("   BUNDLE_ID: \(dict["BUNDLE_ID"] as? String ?? "Missing")")
            } else {
                Logger.error("❌ Could not read plist contents")
            }
        } else {
            Logger.error("❌ GoogleService-Info.plist NOT FOUND!")
        }
    }
}

@main
struct CollegeManagementSystemApp: App {
    // Register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
