import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var auth: AuthController
    @StateObject private var notificationsManager = NotificationsManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                
                UsersView()
                    .tag(1)
                
                CreatePostView()
                    .tag(2)
                
                NotificationsView()
                    .tag(3)
                
                LikedPostsView()
                    .tag(4)
                
                ProfileView()
                    .tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Custom Bottom Navigation Bar
            HStack(spacing: 0) {
                TabBarButton(
                    icon: "house.fill",
                    title: "Home",
                    isSelected: selectedTab == 0
                ) {
                    selectedTab = 0
                }
                
                TabBarButton(
                    icon: "person.2.fill",
                    title: "Users",
                    isSelected: selectedTab == 1
                ) {
                    selectedTab = 1
                }
                
                TabBarButton(
                    icon: "plus.circle.fill",
                    title: "Create",
                    isSelected: selectedTab == 2
                ) {
                    selectedTab = 2
                }
                
                TabBarButton(
                    icon: "bell.fill",
                    title: "Alerts",
                    isSelected: selectedTab == 3,
                    badgeCount: notificationsManager.unreadCount
                ) {
                    selectedTab = 3
                }
                
                TabBarButton(
                    icon: "heart.fill",
                    title: "Liked",
                    isSelected: selectedTab == 4
                ) {
                    selectedTab = 4
                }
                
                TabBarButton(
                    icon: "person.fill",
                    title: "Profile",
                    isSelected: selectedTab == 5
                ) {
                    selectedTab = 5
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 30)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.1), radius: 20, y: -5)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    var badgeCount: Int = 0
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .frame(height: 24)
                    
                    if badgeCount > 0 {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Text("\(min(badgeCount, 99))")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 8, y: -8)
                    }
                }
                
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? .blue : .gray)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}
