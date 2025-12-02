import Foundation
import FirebaseFirestore
import FirebaseAuth

class UsersManager: ObservableObject {
    static let shared = UsersManager()
    
    @Published var users: [UserProfile] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    private var listener: ListenerRegistration?
    
    private init() {}
    
    // Fetch all users
    func fetchUsers() {
        isLoading = true
        
        listener = db.collection("users")
            .addSnapshotListener { [weak self] snapshot, error in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    
                    if let error = error {
                        self?.error = error.localizedDescription
                        print("Error fetching users: \(error.localizedDescription)")
                        return
                    }
                    
                    guard let documents = snapshot?.documents else {
                        self?.users = []
                        return
                    }
                    
                    self?.users = documents.compactMap { doc -> UserProfile? in
                        let data = doc.data()
                        
                        guard let username = data["username"] as? String else {
                            return nil
                        }
                        
                        let email = data["email"] as? String
                        let bio = data["bio"] as? String
                        let followersCount = data["followersCount"] as? Int ?? 0
                        let followingCount = data["followingCount"] as? Int ?? 0
                        let postsCount = data["postsCount"] as? Int ?? 0
                        let followers = data["followers"] as? [String] ?? []
                        let following = data["following"] as? [String] ?? []
                        
                        return UserProfile(
                            id: doc.documentID,
                            username: username,
                            email: email,
                            bio: bio,
                            followersCount: followersCount,
                            followingCount: followingCount,
                            postsCount: postsCount,
                            followers: followers,
                            following: following
                        )
                    }
                }
            }
    }
    
    // Create or update user profile
    func createOrUpdateUserProfile(userId: String, username: String, email: String?) {
        let userData: [String: Any] = [
            "username": username,
            "email": email ?? "",
            "bio": "",
            "followersCount": 0,
            "followingCount": 0,
            "postsCount": 0,
            "followers": [],
            "following": [],
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(userId).setData(userData, merge: true) { error in
            if let error = error {
                print("Error creating user profile: \(error.localizedDescription)")
            }
        }
    }
    
    // Get user profile by ID
    func getUserProfile(userId: String, completion: @escaping (UserProfile?) -> Void) {
        db.collection("users").document(userId).getDocument { snapshot, error in
            if let error = error {
                print("Error fetching user profile: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = snapshot?.data(),
                  let username = data["username"] as? String else {
                completion(nil)
                return
            }
            
            let email = data["email"] as? String
            let bio = data["bio"] as? String
            let followersCount = data["followersCount"] as? Int ?? 0
            let followingCount = data["followingCount"] as? Int ?? 0
            let postsCount = data["postsCount"] as? Int ?? 0
            let followers = data["followers"] as? [String] ?? []
            let following = data["following"] as? [String] ?? []
            
            let profile = UserProfile(
                id: userId,
                username: username,
                email: email,
                bio: bio,
                followersCount: followersCount,
                followingCount: followingCount,
                postsCount: postsCount,
                followers: followers,
                following: following
            )
            
            completion(profile)
        }
    }
    
    // Toggle follow/unfollow
    func toggleFollow(userId: String, completion: @escaping (Bool) -> Void) {
        guard let currentUserId = auth.currentUser?.uid else {
            completion(false)
            return
        }
        
        let currentUserRef = db.collection("users").document(currentUserId)
        let targetUserRef = db.collection("users").document(userId)
        var isFollowing = false
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let currentUserDoc: DocumentSnapshot
            let targetUserDoc: DocumentSnapshot
            
            do {
                try currentUserDoc = transaction.getDocument(currentUserRef)
                try targetUserDoc = transaction.getDocument(targetUserRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            guard var currentFollowing = currentUserDoc.data()?["following"] as? [String],
                  var currentFollowingCount = currentUserDoc.data()?["followingCount"] as? Int,
                  var targetFollowers = targetUserDoc.data()?["followers"] as? [String],
                  var targetFollowersCount = targetUserDoc.data()?["followersCount"] as? Int else {
                return nil
            }
            
            if currentFollowing.contains(userId) {
                // Unfollow
                currentFollowing.removeAll { $0 == userId }
                targetFollowers.removeAll { $0 == currentUserId }
                currentFollowingCount = max(0, currentFollowingCount - 1)
                targetFollowersCount = max(0, targetFollowersCount - 1)
                isFollowing = false
            } else {
                // Follow
                currentFollowing.append(userId)
                targetFollowers.append(currentUserId)
                currentFollowingCount += 1
                targetFollowersCount += 1
                isFollowing = true
            }
            
            transaction.updateData([
                "following": currentFollowing,
                "followingCount": currentFollowingCount
            ], forDocument: currentUserRef)
            
            transaction.updateData([
                "followers": targetFollowers,
                "followersCount": targetFollowersCount
            ], forDocument: targetUserRef)
            
            return nil
        }) { (_, error) in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error toggling follow: \(error.localizedDescription)")
                    completion(false)
                } else {
                    // Create notification only when following (not unfollowing)
                    if isFollowing {
                        NotificationsManager.shared.createNotification(
                            type: .follow,
                            toUserId: userId
                        )
                    }
                    completion(true)
                }
            }
        }
    }
    
    // Fetch user's posts
    func fetchUserPosts(userId: String, username: String, completion: @escaping ([Post]) -> Void) {
        print("Fetching posts for userId: \(userId), username: \(username)")
        db.collection("posts")
            .whereField("authorId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching user posts: \(error.localizedDescription)")
                    completion([])
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("No documents found for user \(username)")
                    completion([])
                    return
                }
                
                print("Found \(documents.count) documents for user \(username)")
                
                let posts = documents.compactMap { doc -> Post? in
                    let data = doc.data()
                    
                    guard let authorUsername = data["authorUsername"] as? String,
                          let content = data["content"] as? String,
                          let timestamp = data["timestamp"] as? Timestamp else {
                        return nil
                    }
                    
                    let authorId = data["authorId"] as? String ?? userId
                    let authorEmail = data["authorEmail"] as? String
                    let likesCount = data["likesCount"] as? Int ?? 0
                    let likedBy = data["likedBy"] as? [String] ?? []
                    let currentUserId = self.auth.currentUser?.uid ?? ""
                    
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
                .sorted { $0.timestamp > $1.timestamp } // Sort in Swift instead of Firestore
                
                print("Successfully parsed \(posts.count) posts for user \(username)")
                DispatchQueue.main.async {
                    completion(posts)
                }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    deinit {
        stopListening()
    }
}
