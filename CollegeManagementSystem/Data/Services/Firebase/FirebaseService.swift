//
//  FirebaseService.swift
//  CollegeManagementSystem
//
//  Created by KP Vishnu Sai on 02/11/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class FirebaseService {
    
    // MARK: - Singleton
    static let shared = FirebaseService()
    
    // MARK: - Properties
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    
    private init() {
        configureFirestore()
    }
    
    // MARK: - Configuration

    private func configureFirestore() {
        let db = Firestore.firestore()
        var settings = db.settings
        
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: FirestoreCacheSizeUnlimited as NSNumber)
        
        db.settings = settings
    }


    
    // MARK: - Current User
    
    var currentUserId: String? {
        return auth.currentUser?.uid
    }
    
    var isUserLoggedIn: Bool {
        return auth.currentUser != nil
    }
    
    // MARK: - Generic CRUD Operations
    
    /// Create a document in a collection
    func create<T: Encodable>(
        _ object: T,
        in collection: String,
        documentId: String? = nil
    ) async throws -> String {
        
        let docRef: DocumentReference
        
        if let documentId = documentId {
            docRef = db.collection(collection).document(documentId)
        } else {
            docRef = db.collection(collection).document()
        }
        
        try docRef.setData(from: object)
        
        Logger.log("✅ Created document in \(collection): \(docRef.documentID)")
        return docRef.documentID
    }
    
    /// Read a document from a collection
    func read<T: Decodable>(
        from collection: String,
        documentId: String,
        as type: T.Type
    ) async throws -> T {
        
        let docRef = db.collection(collection).document(documentId)
        let document = try await docRef.getDocument()
        
        guard document.exists else {
            throw FirebaseError.documentNotFound
        }
        
        let object = try document.data(as: T.self)
        Logger.log("✅ Read document from \(collection): \(documentId)")
        return object
    }
    
    /// Update a document in a collection
    func update(
        in collection: String,
        documentId: String,
        data: [String: Any]
    ) async throws {
        
        var updateData = data
        updateData["updatedAt"] = FieldValue.serverTimestamp()
        
        let docRef = db.collection(collection).document(documentId)
        try await docRef.updateData(updateData)
        
        Logger.log("✅ Updated document in \(collection): \(documentId)")
    }
    
    /// Delete a document from a collection
    func delete(
        from collection: String,
        documentId: String
    ) async throws {
        
        let docRef = db.collection(collection).document(documentId)
        try await docRef.delete()
        
        Logger.log("✅ Deleted document from \(collection): \(documentId)")
    }
    
    /// Get all documents from a collection
    func getAll<T: Decodable>(
        from collection: String,
        as type: T.Type,
        limit: Int? = nil
    ) async throws -> [T] {
        
        var query: Query = db.collection(collection)
        
        if let limit = limit {
            query = query.limit(to: limit)
        }
        
        let snapshot = try await query.getDocuments()
        let objects = try snapshot.documents.compactMap { doc in
            try doc.data(as: T.self)
        }
        
        Logger.log("✅ Fetched \(objects.count) documents from \(collection)")
        return objects
    }
    
    /// Query documents with filters
    func query<T: Decodable>(
        from collection: String,
        where field: String,
        isEqualTo value: Any,
        as type: T.Type,
        limit: Int? = nil
    ) async throws -> [T] {
        
        var query: Query = db.collection(collection).whereField(field, isEqualTo: value)
        
        if let limit = limit {
            query = query.limit(to: limit)
        }
        
        let snapshot = try await query.getDocuments()
        let objects = try snapshot.documents.compactMap { doc in
            try doc.data(as: T.self)
        }
        
        Logger.log("✅ Queried \(objects.count) documents from \(collection)")
        return objects
    }
    
    // MARK: - Batch Operations
    
    /// Perform batch write operation
    func batchWrite(_ operations: @escaping (WriteBatch) -> Void) async throws {
        let batch = db.batch()
        operations(batch)
        try await batch.commit()
        Logger.log("✅ Batch write completed")
    }
    
    // MARK: - Real-time Listeners
    
    /// Listen to document changes
    func listen<T: Decodable>(
        to collection: String,
        documentId: String,
        as type: T.Type,
        onChange: @escaping (Result<T, Error>) -> Void
    ) -> ListenerRegistration {
        
        let docRef = db.collection(collection).document(documentId)
        
        return docRef.addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                onChange(.failure(FirebaseError.documentNotFound))
                return
            }
            
            do {
                let object = try snapshot.data(as: T.self)
                onChange(.success(object))
            } catch {
                onChange(.failure(error))
            }
        }
    }
    
    /// Listen to collection changes
    func listenToCollection<T: Decodable>(
        _ collection: String,
        as type: T.Type,
        onChange: @escaping (Result<[T], Error>) -> Void
    ) -> ListenerRegistration {
        
        return db.collection(collection).addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }
            
            guard let snapshot = snapshot else {
                onChange(.failure(FirebaseError.snapshotError))
                return
            }
            
            do {
                let objects = try snapshot.documents.compactMap { doc in
                    try doc.data(as: T.self)
                }
                onChange(.success(objects))
            } catch {
                onChange(.failure(error))
            }
        }
    }
}

// MARK: - Firebase Errors

enum FirebaseError: LocalizedError {
    case documentNotFound
    case snapshotError
    case encodingError
    case decodingError
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .documentNotFound:
            return "Document not found"
        case .snapshotError:
            return "Error fetching snapshot"
        case .encodingError:
            return "Error encoding data"
        case .decodingError:
            return "Error decoding data"
        case .unknownError:
            return "Unknown error occurred"
        }
    }
}
