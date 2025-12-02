import SwiftUI

struct LikedPostsView: View {
    @StateObject private var postsManager = PostsManager.shared
    @EnvironmentObject var auth: AuthController
    @State private var showDeleteAlert = false
    @State private var postToDelete: Post?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.pink.opacity(0.1), Color.red.opacity(0.1), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Liked Posts")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                if postsManager.likedPosts.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No liked posts yet")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("Posts you like will appear here")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary.opacity(0.8))
                        
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(postsManager.likedPosts) { post in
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
                        .padding(.top, 8)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .alert("Delete Post", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                postToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let post = postToDelete {
                    postsManager.deletePost(post: post) { success in
                        if success {
                            postToDelete = nil
                        }
                    }
                }
            }
        } message: {
            Text("Are you sure you want to delete this post? This action cannot be undone.")
        }
    }
    
    private func binding(for post: Post) -> Binding<Post> {
        guard let index = postsManager.posts.firstIndex(where: { $0.id == post.id }) else {
            return .constant(post)
        }
        return $postsManager.posts[index]
    }
}
