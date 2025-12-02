import Foundation

struct UserProfile: Identifiable, Codable {
    let id: String
    var username: String
    var email: String?
    var bio: String?
    var followersCount: Int
    var followingCount: Int
    var postsCount: Int
    var followers: [String]
    var following: [String]
    
    init(
        id: String,
        username: String,
        email: String? = nil,
        bio: String? = nil,
        followersCount: Int = 0,
        followingCount: Int = 0,
        postsCount: Int = 0,
        followers: [String] = [],
        following: [String] = []
    ) {
        self.id = id
        self.username = username
        self.email = email
        self.bio = bio
        self.followersCount = followersCount
        self.followingCount = followingCount
        self.postsCount = postsCount
        self.followers = followers
        self.following = following
    }
    
    func isFollowing(userId: String) -> Bool {
        following.contains(userId)
    }
}
