import Foundation
import FirebaseFirestore
import FirebaseAuth

class PostsManager: ObservableObject {
    static let shared = PostsManager()
    
    @Published var posts: [Post] = []
    @Published var likedPosts: [Post] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    private var listener: ListenerRegistration?
    
    private init() {}
    
    // Create a new post
    func createPost(content: String, completion: @escaping (Bool, String?) -> Void) {
        guard let currentUser = auth.currentUser else {
            completion(false, "User not authenticated")
            return
        }
        
        guard !content.isEmpty else {
            completion(false, "Post content cannot be empty")
            return
        }
        
        isLoading = true
        
        let postData: [String: Any] = [
            "authorId": currentUser.uid,
            "authorUsername": currentUser.displayName ?? currentUser.email?.components(separatedBy: "@").first ?? "User",
            "authorEmail": currentUser.email ?? "",
            "content": content,
            "timestamp": Timestamp(date: Date()),
            "likesCount": 0,
            "likedBy": []
        ]
        
        db.collection("posts").addDocument(data: postData) { [weak self] error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.error = error.localizedDescription
                    completion(false, error.localizedDescription)
                } else {
                    completion(true, nil)
                }
            }
        }
    }
    
    // Fetch all posts with real-time updates
    func fetchPosts() {
        isLoading = true
        
        listener = db.collection("posts")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    
                    if let error = error {
                        self?.error = error.localizedDescription
                        print("Error fetching posts: \(error.localizedDescription)")
                        return
                    }
                    
                    guard let documents = snapshot?.documents else {
                        self?.posts = []
                        return
                    }
                    
                    self?.posts = documents.compactMap { doc -> Post? in
                        let data = doc.data()
                        
                        guard let authorUsername = data["authorUsername"] as? String,
                              let content = data["content"] as? String,
                              let timestamp = data["timestamp"] as? Timestamp else {
                            return nil
                        }
                        
                        let authorId = data["authorId"] as? String ?? ""
                        let authorEmail = data["authorEmail"] as? String
                        let likesCount = data["likesCount"] as? Int ?? 0
                        let likedBy = data["likedBy"] as? [String] ?? []
                        let currentUserId = self?.auth.currentUser?.uid ?? ""
                        
                        let author = User(userId: authorId, username: authorUsername, email: authorEmail)
                        
                        return Post(
                            id: UUID(uuidString: doc.documentID) ?? UUID(),
                            authorId: authorId,
                            author: author,
                            content: content,
                            timestamp: timestamp.dateValue(),
                            likesCount: likesCount,
                            isLiked: likedBy.contains(currentUserId),
                            firestoreId: doc.documentID
                        )
                    }
                    
                    // Update liked posts
                    self?.updateLikedPosts()
                }
            }
    }
    
    // Toggle like on a post
    func toggleLike(post: Post, completion: @escaping (Bool) -> Void) {
        guard let currentUserId = auth.currentUser?.uid,
              let firestoreId = post.firestoreId else {
            completion(false)
            return
        }
        
        let postRef = db.collection("posts").document(firestoreId)
        let isCurrentlyLiked = post.isLiked
        let postAuthorId = post.authorId
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let postDocument: DocumentSnapshot
            do {
                try postDocument = transaction.getDocument(postRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            guard var likedBy = postDocument.data()?["likedBy"] as? [String],
                  let currentLikes = postDocument.data()?["likesCount"] as? Int else {
                return nil
            }
            
            if likedBy.contains(currentUserId) {
                // Unlike
                likedBy.removeAll { $0 == currentUserId }
                transaction.updateData([
                    "likedBy": likedBy,
                    "likesCount": max(0, currentLikes - 1)
                ], forDocument: postRef)
            } else {
                // Like
                likedBy.append(currentUserId)
                transaction.updateData([
                    "likedBy": likedBy,
                    "likesCount": currentLikes + 1
                ], forDocument: postRef)
            }
            
            return nil
        }) { (_, error) in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error toggling like: \(error.localizedDescription)")
                    completion(false)
                } else {
                    // Create notification only when liking (not unliking)
                    if !isCurrentlyLiked && postAuthorId != currentUserId {
                        NotificationsManager.shared.createNotification(
                            type: .like,
                            toUserId: postAuthorId,
                            postId: firestoreId
                        )
                    }
                    completion(true)
                }
            }
        }
    }
    
    // Delete a post
    func deletePost(post: Post, completion: @escaping (Bool) -> Void) {
        guard let firestoreId = post.firestoreId else {
            completion(false)
            return
        }
        
        db.collection("posts").document(firestoreId).delete { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error deleting post: \(error.localizedDescription)")
                    completion(false)
                } else {
                    completion(true)
                }
            }
        }
    }
    
    // Update liked posts array
    private func updateLikedPosts() {
        likedPosts = posts.filter { $0.isLiked }
    }
    
    // Stop listening to posts
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    deinit {
        stopListening()
    }
}
