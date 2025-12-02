import Foundation
import FirebaseFirestore
import FirebaseAuth

class CommentsManager: ObservableObject {
    static let shared = CommentsManager()
    
    @Published var comments: [Comment] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    private var listener: ListenerRegistration?
    
    private init() {}
    
    // Add a comment to a post
    func addComment(postId: String, postAuthorId: String, content: String, completion: @escaping (Bool, String?) -> Void) {
        guard let currentUser = auth.currentUser else {
            completion(false, "User not authenticated")
            return
        }
        
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            completion(false, "Comment cannot be empty")
            return
        }
        
        let commentData: [String: Any] = [
            "postId": postId,
            "authorId": currentUser.uid,
            "authorUsername": currentUser.displayName ?? currentUser.email?.components(separatedBy: "@").first ?? "User",
            "content": content,
            "timestamp": Timestamp(date: Date())
        ]
        
        db.collection("comments").addDocument(data: commentData) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.error = error.localizedDescription
                    completion(false, error.localizedDescription)
                } else {
                    // Create notification if commenting on someone else's post
                    if postAuthorId != currentUser.uid {
                        NotificationsManager.shared.createNotification(
                            type: .comment,
                            toUserId: postAuthorId,
                            postId: postId,
                            commentText: content
                        )
                    }
                    completion(true, nil)
                }
            }
        }
    }
    
    // Fetch comments for a specific post with real-time updates
    func fetchComments(postId: String) {
        isLoading = true
        
        listener?.remove()
        
        listener = db.collection("comments")
            .whereField("postId", isEqualTo: postId)
            .addSnapshotListener { [weak self] snapshot, error in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    
                    if let error = error {
                        self?.error = error.localizedDescription
                        print("Error fetching comments: \(error.localizedDescription)")
                        return
                    }
                    
                    guard let documents = snapshot?.documents else {
                        self?.comments = []
                        return
                    }
                    
                    self?.comments = documents.compactMap { doc -> Comment? in
                        let data = doc.data()
                        
                        guard let postId = data["postId"] as? String,
                              let authorId = data["authorId"] as? String,
                              let authorUsername = data["authorUsername"] as? String,
                              let content = data["content"] as? String,
                              let timestamp = data["timestamp"] as? Timestamp else {
                            return nil
                        }
                        
                        return Comment(
                            id: UUID(uuidString: doc.documentID) ?? UUID(),
                            postId: postId,
                            authorId: authorId,
                            authorUsername: authorUsername,
                            content: content,
                            timestamp: timestamp.dateValue(),
                            firestoreId: doc.documentID
                        )
                    }
                    .sorted { $0.timestamp > $1.timestamp }
                }
            }
    }
    
    // Delete a comment
    func deleteComment(comment: Comment, completion: @escaping (Bool) -> Void) {
        guard let firestoreId = comment.firestoreId else {
            completion(false)
            return
        }
        
        guard comment.authorId == auth.currentUser?.uid else {
            print("Cannot delete comment: user is not the author")
            completion(false)
            return
        }
        
        db.collection("comments").document(firestoreId).delete { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error deleting comment: \(error.localizedDescription)")
                    completion(false)
                } else {
                    completion(true)
                }
            }
        }
    }
    
    // Get comment count for a post
    func getCommentCount(postId: String, completion: @escaping (Int) -> Void) {
        db.collection("comments")
            .whereField("postId", isEqualTo: postId)
            .getDocuments { snapshot, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Error getting comment count: \(error.localizedDescription)")
                        completion(0)
                        return
                    }
                    
                    completion(snapshot?.documents.count ?? 0)
                }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
        comments = []
    }
    
    deinit {
        stopListening()
    }
}
