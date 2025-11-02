//
//  Professor.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseFirestore

struct Professor: Identifiable, Codable {
    var id: String
    var userId: String  // Reference to users collection
    var employeeId: String
    var departmentId: String?
    var designation: String  // e.g., "Assistant Professor", "Associate Professor"
    var specialization: [String]
    var joiningDate: Date
    var qualification: String  // e.g., "Ph.D. in Computer Science"
    var experienceYears: Int
    var isHOD: Bool  // Is Head of Department
    var cabinNumber: String?
    var officeHours: String?  // e.g., "Mon-Fri: 2-4 PM"
    var researchInterests: [String]?
    var publications: Int?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // MARK: - Initializer
    init(
        id: String = UUID().uuidString,
        userId: String,
        employeeId: String,
        departmentId: String? = nil,
        designation: String,
        specialization: [String] = [],
        joiningDate: Date = Date(),
        qualification: String,
        experienceYears: Int = 0,
        isHOD: Bool = false,
        cabinNumber: String? = nil,
        officeHours: String? = nil,
        researchInterests: [String]? = nil,
        publications: Int? = nil,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.employeeId = employeeId
        self.departmentId = departmentId
        self.designation = designation
        self.specialization = specialization
        self.joiningDate = joiningDate
        self.qualification = qualification
        self.experienceYears = experienceYears
        self.isHOD = isHOD
        self.cabinNumber = cabinNumber
        self.officeHours = officeHours
        self.researchInterests = researchInterests
        self.publications = publications
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "userId": userId,
            "employeeId": employeeId,
            "designation": designation,
            "specialization": specialization,
            "qualification": qualification,
            "experienceYears": experienceYears,
            "isHOD": isHOD,
            "isActive": isActive,
            "joiningDate": Timestamp(date: joiningDate),
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
        
        if let departmentId = departmentId { dict["departmentId"] = departmentId }
        if let cabinNumber = cabinNumber { dict["cabinNumber"] = cabinNumber }
        if let officeHours = officeHours { dict["officeHours"] = officeHours }
        if let researchInterests = researchInterests { dict["researchInterests"] = researchInterests }
        if let publications = publications { dict["publications"] = publications }
        
        return dict
    }
}

// MARK: - Designation Enum
enum ProfessorDesignation: String, CaseIterable, Codable {
    case assistantProfessor = "Assistant Professor"
    case associateProfessor = "Associate Professor"
    case professor = "Professor"
    case lecturer = "Lecturer"
    case seniorLecturer = "Senior Lecturer"
    case visitingProfessor = "Visiting Professor"
}
