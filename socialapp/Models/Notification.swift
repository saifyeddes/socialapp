import Foundation

enum NotificationType: String, Codable {
    case like
    case comment
    case follow
}

struct AppNotification: Identifiable, Codable {
    let id: UUID
    let type: NotificationType
    let fromUserId: String
    let fromUsername: String
    let toUserId: String
    var postId: String?
    var commentText: String?
    let timestamp: Date
    var isRead: Bool
    var firestoreId: String?
    
    init(id: UUID = UUID(), type: NotificationType, fromUserId: String, fromUsername: String, toUserId: String, postId: String? = nil, commentText: String? = nil, timestamp: Date = Date(), isRead: Bool = false, firestoreId: String? = nil) {
        self.id = id
        self.type = type
        self.fromUserId = fromUserId
        self.fromUsername = fromUsername
        self.toUserId = toUserId
        self.postId = postId
        self.commentText = commentText
        self.timestamp = timestamp
        self.isRead = isRead
        self.firestoreId = firestoreId
    }
    
    var message: String {
        switch type {
        case .like:
            return "\(fromUsername) liked your post"
        case .comment:
            return "\(fromUsername) commented: \(commentText ?? "")"
        case .follow:
            return "\(fromUsername) started following you"
        }
    }
    
    var iconName: String {
        switch type {
        case .like:
            return "heart.fill"
        case .comment:
            return "bubble.left.fill"
        case .follow:
            return "person.fill.badge.plus"
        }
    }
}
