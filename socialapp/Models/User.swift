import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    var userId: String? // Firebase user ID
    var username: String
    var email: String?

    init(id: UUID = UUID(), userId: String? = nil, username: String, email: String? = nil) {
        self.id = id
        self.userId = userId
        self.username = username
        self.email = email
    }
}
