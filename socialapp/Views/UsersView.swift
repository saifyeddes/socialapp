import SwiftUI

struct UsersView: View {
    @StateObject private var usersManager = UsersManager.shared
    @EnvironmentObject var auth: AuthController
    @State private var searchText = ""
    
    var filteredUsers: [UserProfile] {
        if searchText.isEmpty {
            return usersManager.users.filter { $0.username != auth.currentUser?.username }
        } else {
            return usersManager.users.filter { user in
                user.username != auth.currentUser?.username &&
                (user.username.localizedCaseInsensitiveContains(searchText) ||
                 user.email?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.green.opacity(0.1), Color.blue.opacity(0.1), Color.white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Text("Discover Users")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    // Search Bar
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search users...", text: $searchText)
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
                    .padding(.bottom, 16)
                    
                    // Users List
                    if usersManager.isLoading && usersManager.users.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Loading users...")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    } else if filteredUsers.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            Image(systemName: searchText.isEmpty ? "person.2" : "magnifyingglass")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))
                            Text(searchText.isEmpty ? "No users yet" : "No users found")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.secondary)
                            Text(searchText.isEmpty ? "Users will appear here" : "Try a different search")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary.opacity(0.8))
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredUsers) { user in
                                    NavigationLink(destination: UserProfileDetailView(userProfile: user)) {
                                        UserCardView(user: user)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
            .onAppear {
                usersManager.fetchUsers()
            }
            .navigationBarHidden(true)
        }
    }
}

struct UserCardView: View {
    let user: UserProfile
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.green, Color.blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Text(user.username.prefix(1).uppercased())
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.username)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                if let bio = user.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                } else {
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            Text("\(user.followersCount)")
                                .font(.system(size: 13, weight: .semibold))
                            Text("followers")
                                .font(.system(size: 13))
                        }
                        .foregroundColor(.secondary)
                        
                        HStack(spacing: 4) {
                            Text("\(user.postsCount)")
                                .font(.system(size: 13, weight: .semibold))
                            Text("posts")
                                .font(.system(size: 13))
                        }
                        .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
        )
    }
}
