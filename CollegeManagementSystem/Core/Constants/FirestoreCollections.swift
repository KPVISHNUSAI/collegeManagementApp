//
//  FirestoreCollections.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
// Centralized Firestore collection names
// Use this to avoid typos and maintain consistency
struct FirestoreCollections {
    
    // MARK: - User Collections
    static let users = "users"
    static let students = "students"  // For student-specific extended data
    static let professors = "professors"  // For professor-specific extended data
    static let admins = "admins"  // For admin-specific extended data
    static let parents = "parents"  // For parent-specific data
    
    // MARK: - Academic Collections
    static let departments = "departments"
    static let courses = "courses"
    static let subjects = "subjects"
    static let batches = "batches"
    static let sections = "sections"
    static let semesters = "semesters"
    static let academicYears = "academicYears"
    static let curriculums = "curriculums"
    
    // MARK: - Enrollment & Teaching
    static let enrollments = "enrollments"
    static let teachingAssignments = "teachingAssignments"
    static let mentorships = "mentorships"
    
    // MARK: - Attendance Collections
    static let attendanceSessions = "attendanceSessions"
    static let attendanceRecords = "attendanceRecords"
    static let studentAttendanceSummary = "studentAttendanceSummary"
    static let leaveApplications = "leaveApplications"
    
    // MARK: - Assessment Collections
    static let exams = "exams"
    static let examSchedules = "examSchedules"
    static let marks = "marks"
    static let grades = "grades"
    static let assignments = "assignments"
    static let assignmentSubmissions = "assignmentSubmissions"
    static let quizzes = "quizzes"
    static let markSheets = "markSheets"
    static let gradeCards = "gradeCards"
    
    // MARK: - Schedule Collections
    static let timetables = "timetables"
    static let timeSlots = "timeSlots"
    static let classSchedules = "classSchedules"
    static let examSchedule = "examSchedule"
    static let holidays = "holidays"
    static let events = "events"
    
    // MARK: - Communication Collections
    static let notifications = "notifications"
    static let announcements = "announcements"
    static let reports = "reports"
    static let parentReports = "parentReports"
    static let messages = "messages"
    static let conversations = "conversations"
    static let feedback = "feedback"
    
    // MARK: - Library Collections
    static let books = "books"
    static let bookIssues = "bookIssues"
    static let libraryFines = "libraryFines"
    
    // MARK: - Finance Collections
    static let feeStructures = "feeStructures"
    static let feePayments = "feePayments"
    static let receipts = "receipts"
    
    // MARK: - Infrastructure Collections
    static let rooms = "rooms"
    static let buildings = "buildings"
    static let resources = "resources"
    
    // MARK: - System Collections
    static let appSettings = "appSettings"
    static let systemLogs = "systemLogs"
    static let analytics = "analytics"
}
