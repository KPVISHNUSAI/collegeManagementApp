//
//  Student.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseFirestore

struct Student: Identifiable, Codable {
    var id: String
    var userId: String  // Reference to users collection
    var enrollmentNumber: String
    var batchId: String?
    var sectionId: String?
    var courseId: String?
    var departmentId: String?
    var semester: Int
    var academicYearId: String?
    var mentorId: String?  // Professor who mentors this student
    var parentId: String?
    var admissionDate: Date
    var bloodGroup: String?
    var emergencyContact: EmergencyContact?
    var currentCGPA: Double?
    var totalCredits: Int?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // MARK: - Initializer
    init(
        id: String = UUID().uuidString,
        userId: String,
        enrollmentNumber: String,
        batchId: String? = nil,
        sectionId: String? = nil,
        courseId: String? = nil,
        departmentId: String? = nil,
        semester: Int = 1,
        academicYearId: String? = nil,
        mentorId: String? = nil,
        parentId: String? = nil,
        admissionDate: Date = Date(),
        bloodGroup: String? = nil,
        emergencyContact: EmergencyContact? = nil,
        currentCGPA: Double? = nil,
        totalCredits: Int? = nil,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.enrollmentNumber = enrollmentNumber
        self.batchId = batchId
        self.sectionId = sectionId
        self.courseId = courseId
        self.departmentId = departmentId
        self.semester = semester
        self.academicYearId = academicYearId
        self.mentorId = mentorId
        self.parentId = parentId
        self.admissionDate = admissionDate
        self.bloodGroup = bloodGroup
        self.emergencyContact = emergencyContact
        self.currentCGPA = currentCGPA
        self.totalCredits = totalCredits
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "userId": userId,
            "enrollmentNumber": enrollmentNumber,
            "semester": semester,
            "isActive": isActive,
            "admissionDate": Timestamp(date: admissionDate),
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
        
        if let batchId = batchId { dict["batchId"] = batchId }
        if let sectionId = sectionId { dict["sectionId"] = sectionId }
        if let courseId = courseId { dict["courseId"] = courseId }
        if let departmentId = departmentId { dict["departmentId"] = departmentId }
        if let academicYearId = academicYearId { dict["academicYearId"] = academicYearId }
        if let mentorId = mentorId { dict["mentorId"] = mentorId }
        if let parentId = parentId { dict["parentId"] = parentId }
        if let bloodGroup = bloodGroup { dict["bloodGroup"] = bloodGroup }
        if let currentCGPA = currentCGPA { dict["currentCGPA"] = currentCGPA }
        if let totalCredits = totalCredits { dict["totalCredits"] = totalCredits }
        
        if let emergencyContact = emergencyContact {
            dict["emergencyContact"] = [
                "name": emergencyContact.name,
                "relationship": emergencyContact.relationship,
                "phoneNumber": emergencyContact.phoneNumber,
                "email": emergencyContact.email ?? ""
            ]
        }
        
        return dict
    }
}

struct EmergencyContact: Codable, Equatable {
    var name: String
    var relationship: String
    var phoneNumber: String
    var email: String?
}
