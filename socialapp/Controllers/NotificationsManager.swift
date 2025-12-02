import Foundation
import FirebaseFirestore
import FirebaseAuth

class NotificationsManager: ObservableObject {
    static let shared = NotificationsManager()
    
    @Published var notifications: [AppNotification] = []
    @Published var unreadCount: Int = 0
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    private var listener: ListenerRegistration?
    
    private init() {}
    
    // Create a notification
    func createNotification(type: NotificationType, toUserId: String, postId: String? = nil, commentText: String? = nil) {
        guard let currentUser = auth.currentUser else { return }
        
        // Don't create notification for your own actions
        if toUserId == currentUser.uid {
            return
        }
        
        let notificationData: [String: Any] = [
            "type": type.rawValue,
            "fromUserId": currentUser.uid,
            "fromUsername": currentUser.displayName ?? currentUser.email?.components(separatedBy: "@").first ?? "User",
            "toUserId": toUserId,
            "postId": postId ?? "",
            "commentText": commentText ?? "",
            "timestamp": Timestamp(date: Date()),
            "isRead": false
        ]
        
        db.collection("notifications").addDocument(data: notificationData) { error in
            if let error = error {
                print("Error creating notification: \(error.localizedDescription)")
            }
        }
    }
    
    // Fetch notifications for current user with real-time updates
    func fetchNotifications() {
        guard let currentUserId = auth.currentUser?.uid else { return }
        
        isLoading = true
        
        listener?.remove()
        
        listener = db.collection("notifications")
            .whereField("toUserId", isEqualTo: currentUserId)
            .addSnapshotListener { [weak self] snapshot, error in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    
                    if let error = error {
                        self?.error = error.localizedDescription
                        print("Error fetching notifications: \(error.localizedDescription)")
                        return
                    }
                    
                    guard let documents = snapshot?.documents else {
                        self?.notifications = []
                        self?.unreadCount = 0
                        return
                    }
                    
                    self?.notifications = documents.compactMap { doc -> AppNotification? in
                        let data = doc.data()
                        
                        guard let typeString = data["type"] as? String,
                              let type = NotificationType(rawValue: typeString),
                              let fromUserId = data["fromUserId"] as? String,
                              let fromUsername = data["fromUsername"] as? String,
                              let toUserId = data["toUserId"] as? String,
                              let timestamp = data["timestamp"] as? Timestamp else {
                            return nil
                        }
                        
                        let postId = data["postId"] as? String
                        let commentText = data["commentText"] as? String
                        let isRead = data["isRead"] as? Bool ?? false
                        
                        return AppNotification(
                            id: UUID(uuidString: doc.documentID) ?? UUID(),
                            type: type,
                            fromUserId: fromUserId,
                            fromUsername: fromUsername,
                            toUserId: toUserId,
                            postId: postId,
                            commentText: commentText,
                            timestamp: timestamp.dateValue(),
                            isRead: isRead,
                            firestoreId: doc.documentID
                        )
                    }
                    .sorted { $0.timestamp > $1.timestamp }
                    
                    // Update unread count
                    self?.unreadCount = self?.notifications.filter { !$0.isRead }.count ?? 0
                }
            }
    }
    
    // Mark notification as read
    func markAsRead(notification: AppNotification) {
        guard let firestoreId = notification.firestoreId else { return }
        
        db.collection("notifications").document(firestoreId).updateData([
            "isRead": true
        ]) { error in
            if let error = error {
                print("Error marking notification as read: \(error.localizedDescription)")
            }
        }
    }
    
    // Mark all notifications as read
    func markAllAsRead() {
        guard let currentUserId = auth.currentUser?.uid else { return }
        
        db.collection("notifications")
            .whereField("toUserId", isEqualTo: currentUserId)
            .whereField("isRead", isEqualTo: false)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching unread notifications: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                let batch = self.db.batch()
                for doc in documents {
                    batch.updateData(["isRead": true], forDocument: doc.reference)
                }
                
                batch.commit { error in
                    if let error = error {
                        print("Error marking all as read: \(error.localizedDescription)")
                    }
                }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
        notifications = []
        unreadCount = 0
    }
    
    deinit {
        stopListening()
    }
}
