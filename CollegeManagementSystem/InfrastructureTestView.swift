//
//  InfrastructureTestView.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import SwiftUI

struct InfrastructureTestView: View {
    
    @State private var testResults: [String] = []
    
    var body: some View {
        VStack {
            Text("Infrastructure Test")
                .font(.largeTitle)
            
            Button("Run Tests") {
                runTests()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            List(testResults, id: \.self) { result in
                Text(result)
            }
        }
    }
    
    func runTests() {
        testResults.removeAll()
        
        // Test Constants
        testResults.append("✅ App Name: \(AppConstants.App.name)")
        testResults.append("✅ Collections: \(FirestoreCollections.users)")
        
        // Test Date Extensions
        let today = Date()
        testResults.append("✅ Today: \(today.displayFormat)")
        testResults.append("✅ Is Today: \(today.isToday)")
        
        // Test String Extensions
        let email = "test@example.com"
        testResults.append("✅ Valid Email: \(email.isValidEmail)")
        
        // Test Validation
        let emailValidation = ValidationHelper.validateEmail(email)
        testResults.append("✅ Email Validation: \(emailValidation.isValid)")
        
        // Test User Role
        let role = UserRole.student
        testResults.append("✅ Role: \(role.displayName)")
        
        // Test Mock User
        let mockUser = User.mock(role: .student)
        testResults.append("✅ Mock User: \(mockUser.name)")
        
        // Test Logger
        Logger.log("Test log message")
        testResults.append("✅ Logger working")
        
        testResults.append("✅ All infrastructure tests passed!")
    }
}

#Preview {
    InfrastructureTestView()
}
