import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @EnvironmentObject var auth: AuthController
    @StateObject private var usersManager = UsersManager.shared
    @State private var currentUserProfile: UserProfile?
    @State private var isLoading = false
    
    var displayFollowersCount: Int {
        currentUserProfile?.followersCount ?? 0
    }
    
    var displayFollowingCount: Int {
        currentUserProfile?.followingCount ?? 0
    }
    
    var displayPostsCount: Int {
        currentUserProfile?.postsCount ?? 0
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1), Color.white],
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
                                    colors: [Color.blue, Color.purple, Color.pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text(auth.currentUser?.username.prefix(1).uppercased() ?? "U")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .shadow(color: .blue.opacity(0.3), radius: 20, y: 10)
                        
                        Text(auth.currentUser?.username ?? "User")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text(auth.currentUser?.email ?? "user@example.com")
                            .font(.system(size: 15))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 32)
                    
                    // Stats
                    HStack(spacing: 0) {
                        StatView(number: "\(displayPostsCount)", title: "Posts")
                        
                        Divider()
                            .frame(height: 40)
                        
                        StatView(number: "\(displayFollowersCount)", title: "Followers")
                        
                        Divider()
                            .frame(height: 40)
                        
                        StatView(number: "\(displayFollowingCount)", title: "Following")
                    }
                    .padding(.horizontal, 40)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
                    )
                    .padding(.horizontal, 20)
                    
                    // Logout Button
                    Button(action: {
                        withAnimation {
                            auth.logout()
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.right.square.fill")
                                .font(.system(size: 20))
                            Text("Log Out")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.red, Color.pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .red.opacity(0.3), radius: 20, y: 10)
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    
                    Spacer()
                        .frame(height: 100)
                }
            }
        }
        .onAppear {
            loadCurrentUserProfile()
        }
    }
    
    private func loadCurrentUserProfile() {
        guard let currentUserId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        usersManager.getUserProfile(userId: currentUserId) { profile in
            currentUserProfile = profile
            isLoading = false
        }
    }
}

struct StatView: View {
    let number: String
    let title: String
    
    var body: some View {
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
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button(action: {
            // Handle menu item action
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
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
        .buttonStyle(ScaleButtonStyle())
    }
}
