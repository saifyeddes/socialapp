import Foundation

struct Post: Identifiable, Codable {
    let id: UUID
    var authorId: String // Firebase user ID of the author
    var author: User
    var content: String
    var timestamp: Date
    var likesCount: Int
    var isLiked: Bool
    var firestoreId: String?
    
    init(
        id: UUID = UUID(),
        authorId: String = "",
        author: User,
        content: String,
        timestamp: Date = Date(),
        likesCount: Int = 0,
        isLiked: Bool = false,
        firestoreId: String? = nil
    ) {
        self.id = id
        self.authorId = authorId
        self.author = author
        self.content = content
        self.timestamp = timestamp
        self.likesCount = likesCount
        self.isLiked = isLiked
        self.firestoreId = firestoreId
    }
}
