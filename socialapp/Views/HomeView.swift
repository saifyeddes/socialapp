import SwiftUI

struct HomeView: View {
    @StateObject private var postsManager = PostsManager.shared
    @EnvironmentObject var auth: AuthController
    @State private var searchText = ""
    @State private var selectedFilter: PostFilter = .all
    @State private var showDeleteAlert = false
    @State private var postToDelete: Post?
    
    enum PostFilter {
        case all, myPosts
        
        var title: String {
            switch self {
            case .all: return "All"
            case .myPosts: return "My Posts"
            }
        }
    }
    
    var filteredPosts: [Post] {
        var posts = postsManager.posts
        
        // Filter by user
        if selectedFilter == .myPosts {
            let currentUsername = auth.currentUser?.username ?? ""
            posts = posts.filter { $0.author.username == currentUsername }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            posts = posts.filter { post in
                post.content.localizedCaseInsensitiveContains(searchText) ||
                post.author.username.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return posts
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Social Feed")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button(action: {
                        // Notifications action
                    }) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.primary)
                            
                            Circle()
                                .fill(Color.red)
                                .frame(width: 8, height: 8)
                                .offset(x: 4, y: -4)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                // Search and Filter
                VStack(spacing: 12) {
                    // Search Bar
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search posts or users...", text: $searchText)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                        
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                    )
                    .padding(.horizontal, 20)
                    
                    // Filter Buttons
                    HStack(spacing: 12) {
                        ForEach([PostFilter.all, PostFilter.myPosts], id: \.self) { filter in
                            Button(action: {
                                withAnimation {
                                    selectedFilter = filter
                                }
                            }) {
                                Text(filter.title)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedFilter == filter ? .white : .primary)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedFilter == filter ? 
                                                  LinearGradient(
                                                    colors: [Color.blue, Color.purple],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                  ) : 
                                                  LinearGradient(
                                                    colors: [Color.white, Color.white],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                  )
                                            )
                                            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                                    )
                            }
                        }
                        
                        Spacer()
                        
                        // Results count
                        Text("\(filteredPosts.count) \(filteredPosts.count == 1 ? "post" : "posts")")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 8)
                
                // Loading or Posts List
                if postsManager.isLoading && postsManager.posts.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading posts...")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else if filteredPosts.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: searchText.isEmpty ? "doc.text" : "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text(searchText.isEmpty ? "No posts yet" : "No posts found")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(searchText.isEmpty ? "Be the first to share something!" : "Try a different search term")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary.opacity(0.8))
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredPosts) { post in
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
                    .refreshable {
                        // Pull to refresh
                        postsManager.fetchPosts()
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
        .onAppear {
            postsManager.fetchPosts()
        }
    }
    
    private func binding(for post: Post) -> Binding<Post> {
        guard let index = postsManager.posts.firstIndex(where: { $0.id == post.id }) else {
            return .constant(post)
        }
        return $postsManager.posts[index]
    }
}

struct PostCardView: View {
    @Binding var post: Post
    let currentUsername: String
    var onLike: (() -> Void)?
    var onDelete: (() -> Void)?
    @State private var showMenu = false
    @State private var showComments = false
    @State private var commentCount: Int = 0
    
    var isMyPost: Bool {
        post.author.username == currentUsername
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author Header
            HStack(spacing: 12) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(post.author.username.prefix(1).uppercased())
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.author.username)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(post.timestamp.timeAgoDisplay())
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    if isMyPost {
                        showMenu = true
                    }
                }) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(90))
                }
                .opacity(isMyPost ? 1 : 0)
                .disabled(!isMyPost)
                .confirmationDialog("Post Options", isPresented: $showMenu) {
                    Button("Delete Post", role: .destructive) {
                        onDelete?()
                    }
                    Button("Cancel", role: .cancel) {}
                }
            }
            
            // Post Content
            Text(post.content)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.primary)
                .lineSpacing(4)
            
            // Actions
            HStack(spacing: 24) {
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        post.isLiked.toggle()
                        post.likesCount += post.isLiked ? 1 : -1
                        onLike?()
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: post.isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(post.isLiked ? .red : .secondary)
                        
                        Text("\(post.likesCount)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                Button(action: {
                    showComments = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "bubble.right")
                            .font(.system(size: 20))
                            .foregroundColor(.secondary)
                        
                        if commentCount > 0 {
                            Text("\(commentCount)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                        } else {
                            Text("Comment")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                Spacer()
                
                Button(action: {
                    // Share action
                }) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
        )
        .onAppear {
            loadCommentCount()
        }
        .sheet(isPresented: $showComments) {
            CommentsView(post: post)
                .onDisappear {
                    loadCommentCount()
                }
        }
    }
    
    private func loadCommentCount() {
        CommentsManager.shared.getCommentCount(postId: post.firestoreId ?? "") { count in
            commentCount = count
        }
    }
}

extension Date {
    func timeAgoDisplay() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
