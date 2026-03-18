import Foundation
import FirebaseFirestore

// MARK: - FirestoreService

class FirestoreService {

    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    private init() {}

    // MARK: - Generic Fetch

    func fetch<T>(
        collection: String,
        whereField field: String? = nil,
        isEqualTo value: Any? = nil,
        arrayContains arrayVal: Any? = nil
    ) async throws -> [(id: String, data: [String: Any])] {

        var query: Query = db.collection(collection)

        if let field = field, let value = value {
            query = query.whereField(field, isEqualTo: value)
        } else if let field = field, let arrayVal = arrayVal {
            query = query.whereField(field, arrayContains: arrayVal)
        }

        let snapshot = try await query.getDocuments()
        return snapshot.documents.map { ($0.documentID, $0.data()) }
    }

    // MARK: - Get by ID

    func getDocument(collection: String, id: String) async throws -> [String: Any]? {
        let doc = try await db.collection(collection).document(id).getDocument()
        return doc.data()
    }

    // MARK: - Save (creates with auto-ID)

    @discardableResult
    func save(collection: String, data: [String: Any]) async throws -> String {
        let ref = try await db.collection(collection).addDocument(data: data)
        return ref.documentID
    }

    // MARK: - Set (creates or overwrites by ID)

    func set(collection: String, id: String, data: [String: Any]) async throws {
        try await db.collection(collection).document(id).setData(data)
    }

    // MARK: - Update

    func update(collection: String, id: String, data: [String: Any]) async throws {
        try await db.collection(collection).document(id).updateData(data)
    }

    // MARK: - Delete

    func delete(collection: String, id: String) async throws {
        try await db.collection(collection).document(id).delete()
    }

    // MARK: - Array union / remove

    func arrayUnion(collection: String, id: String, field: String, values: [Any]) async throws {
        try await db.collection(collection).document(id).updateData([
            field: FieldValue.arrayUnion(values)
        ])
    }

    func arrayRemove(collection: String, id: String, field: String, values: [Any]) async throws {
        try await db.collection(collection).document(id).updateData([
            field: FieldValue.arrayRemove(values)
        ])
    }

    // MARK: - Real-time listener

    func listen(
        collection: String,
        whereField field: String? = nil,
        isEqualTo value: Any? = nil,
        onChange: @escaping ([(id: String, data: [String: Any])]) -> Void
    ) -> ListenerRegistration {

        var query: Query = db.collection(collection)
        if let field = field, let value = value {
            query = query.whereField(field, isEqualTo: value)
        }

        return query.addSnapshotListener { snapshot, _ in
            guard let snapshot = snapshot else { return }
            let docs = snapshot.documents.map { ($0.documentID, $0.data()) }
            onChange(docs)
        }
    }

    // MARK: - Paginated fetch (for large lists)

    func fetchPaginated(
        collection: String,
        orderBy field: String,
        descending: Bool = true,
        pageSize: Int = 20,
        lastDocument: DocumentSnapshot? = nil
    ) async throws -> (items: [(id: String, data: [String: Any])], lastDoc: DocumentSnapshot?) {

        var query = db.collection(collection)
            .order(by: field, descending: descending)
            .limit(to: pageSize)

        if let last = lastDocument {
            query = query.start(afterDocument: last)
        }

        let snapshot = try await query.getDocuments()
        let items = snapshot.documents.map { ($0.documentID, $0.data()) }
        return (items, snapshot.documents.last)
    }
}
