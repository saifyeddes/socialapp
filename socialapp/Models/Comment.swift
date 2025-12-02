import Foundation

struct Comment: Identifiable, Codable {
    let id: UUID
    let postId: String
    let authorId: String
    let authorUsername: String
    let content: String
    let timestamp: Date
    var firestoreId: String?
    
    init(id: UUID = UUID(), postId: String, authorId: String, authorUsername: String, content: String, timestamp: Date = Date(), firestoreId: String? = nil) {
        self.id = id
        self.postId = postId
        self.authorId = authorId
        self.authorUsername = authorUsername
        self.content = content
        self.timestamp = timestamp
        self.firestoreId = firestoreId
    }
}
