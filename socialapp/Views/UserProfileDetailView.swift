import SwiftUI
import FirebaseAuth

struct UserProfileDetailView: View {
    @StateObject private var usersManager = UsersManager.shared
    @StateObject private var postsManager = PostsManager.shared
    @EnvironmentObject var auth: AuthController
    @State private var userPosts: [Post] = []
    @State private var isLoadingPosts = false
    @State private var isFollowing = false
    @State private var showFollowers = false
    @State private var showFollowing = false
    @State private var showDeleteAlert = false
    @State private var postToDelete: Post?
    @State private var currentUserProfile: UserProfile?
    
    let userProfile: UserProfile
    
    var currentUserId: String {
        Auth.auth().currentUser?.uid ?? ""
    }
    
    var displayProfile: UserProfile {
        currentUserProfile ?? userProfile
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.green.opacity(0.1), Color.blue.opacity(0.1), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    VStack(spacing: 16) {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.green, Color.blue, Color.cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text(userProfile.username.prefix(1).uppercased())
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .shadow(color: .green.opacity(0.3), radius: 20, y: 10)
                        
                        Text(userProfile.username)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        if let email = displayProfile.email, !email.isEmpty {
                            Text(email)
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                        }
                        
                        if let bio = displayProfile.bio, !bio.isEmpty {
                            Text(bio)
                                .font(.system(size: 15))
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    }
                    .padding(.top, 32)
                    
                    // Stats
                    HStack(spacing: 0) {
                        StatButtonView(
                            number: "\(displayProfile.postsCount)",
                            title: "Posts",
                            action: {}
                        )
                        
                        Divider()
                            .frame(height: 40)
                        
                        StatButtonView(
                            number: "\(displayProfile.followersCount)",
                            title: "Followers",
                            action: {
                                showFollowers = true
                            }
                        )
                        
                        Divider()
                            .frame(height: 40)
                        
                        StatButtonView(
                            number: "\(displayProfile.followingCount)",
                            title: "Following",
                            action: {
                                showFollowing = true
                            }
                        )
                    }
                    .padding(.horizontal, 40)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
                    )
                    .padding(.horizontal, 20)
                    
                    // Follow Button
                    Button(action: {
                        usersManager.toggleFollow(userId: userProfile.id) { success in
                            if success {
                                isFollowing.toggle()
                                // Refresh the profile to get updated counts
                                refreshUserProfile()
                            }
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: isFollowing ? "person.fill.checkmark" : "person.fill.badge.plus")
                                .font(.system(size: 16))
                            Text(isFollowing ? "Following" : "Follow")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    isFollowing ?
                                    LinearGradient(
                                        colors: [Color.gray, Color.gray.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ) :
                                    LinearGradient(
                                        colors: [Color.green, Color.blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: (isFollowing ? Color.gray : Color.green).opacity(0.3), radius: 15, y: 8)
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Posts Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Posts")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        if isLoadingPosts {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                        } else if userPosts.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "doc.text")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("No posts yet")
                                    .font(.system(size: 16))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(userPosts) { post in
                                    PostCardView(
                                        post: binding(for: post),
                                        currentUsername: auth.currentUser?.username ?? "",
                                        onLike: {
                                            postsManager.toggleLike(post: post) { _ in }
                                        },
                                        onDelete: {
                                            postToDelete = post
                                            showDeleteAlert = true
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.top, 12)
                    
                    Spacer()
                        .frame(height: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            isFollowing = userProfile.followers.contains(currentUserId)
            loadUserPosts()
            refreshUserProfile()
        }
        .sheet(isPresented: $showFollowers) {
            FollowListView(
                title: "Followers",
                userIds: displayProfile.followers
            )
        }
        .sheet(isPresented: $showFollowing) {
            FollowListView(
                title: "Following",
                userIds: displayProfile.following
            )
        }
        .alert("Delete Post", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                postToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let post = postToDelete {
                    postsManager.deletePost(post: post) { success in
                        if success {
                            userPosts.removeAll { $0.id == post.id }
                            postToDelete = nil
                        }
                    }
                }
            }
        } message: {
            Text("Are you sure you want to delete this post? This action cannot be undone.")
        }
    }
    
    private func loadUserPosts() {
        isLoadingPosts = true
        print("Loading posts for user: \(userProfile.username) with ID: \(userProfile.id)")
        usersManager.fetchUserPosts(userId: userProfile.id, username: userProfile.username) { posts in
            print("Received \(posts.count) posts for user \(self.userProfile.username)")
            DispatchQueue.main.async {
                self.userPosts = posts
                self.isLoadingPosts = false
            }
        }
    }
    
    private func refreshUserProfile() {
        usersManager.getUserProfile(userId: userProfile.id) { profile in
            if let profile = profile {
                currentUserProfile = profile
                isFollowing = profile.followers.contains(currentUserId)
            }
        }
    }
    
    private func binding(for post: Post) -> Binding<Post> {
        guard let index = userPosts.firstIndex(where: { $0.id == post.id }) else {
            return .constant(post)
        }
        return $userPosts[index]
    }
}

struct StatButtonView: View {
    let number: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(number)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FollowListView: View {
    @StateObject private var usersManager = UsersManager.shared
    @State private var users: [UserProfile] = []
    @State private var isLoading = true
    
    let title: String
    let userIds: [String]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                } else if users.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.2.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No \(title.lowercased()) yet")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(users) { user in
                                NavigationLink(destination: UserProfileDetailView(userProfile: user)) {
                                    UserCardView(user: user)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            loadUsers()
        }
    }
    
    private func loadUsers() {
        isLoading = true
        var loadedUsers: [UserProfile] = []
        let group = DispatchGroup()
        
        for userId in userIds {
            group.enter()
            usersManager.getUserProfile(userId: userId) { profile in
                if let profile = profile {
                    loadedUsers.append(profile)
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.users = loadedUsers
            self.isLoading = false
        }
    }
}
