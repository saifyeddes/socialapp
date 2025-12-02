import SwiftUI
import FirebaseAuth

struct NotificationsView: View {
    @StateObject private var notificationsManager = NotificationsManager.shared
    @State private var showingMarkAllRead = false
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.green.opacity(0.05), Color.blue.opacity(0.05), Color.white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if notificationsManager.isLoading && notificationsManager.notifications.isEmpty {
                    VStack {
                        ProgressView()
                        Text("Loading notifications...")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                } else if notificationsManager.notifications.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No Notifications")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text("When someone likes your posts, comments, or follows you, you'll see it here")
                            .font(.system(size: 15))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(notificationsManager.notifications) { notification in
                                NotificationRowView(notification: notification)
                                    .onTapGesture {
                                        if !notification.isRead {
                                            notificationsManager.markAsRead(notification: notification)
                                        }
                                    }
                                
                                if notification.id != notificationsManager.notifications.last?.id {
                                    Divider()
                                        .padding(.leading, 72)
                                }
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Notifications")
            .toolbar {
                if !notificationsManager.notifications.isEmpty && notificationsManager.unreadCount > 0 {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Mark All Read") {
                            showingMarkAllRead = true
                        }
                        .font(.system(size: 14))
                    }
                }
            }
            .onAppear {
                notificationsManager.fetchNotifications()
            }
            .alert("Mark All as Read", isPresented: $showingMarkAllRead) {
                Button("Cancel", role: .cancel) {}
                Button("Mark All") {
                    notificationsManager.markAllAsRead()
                }
            } message: {
                Text("Mark all \(notificationsManager.unreadCount) notifications as read?")
            }
        }
    }
}

struct NotificationRowView: View {
    let notification: AppNotification
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Circle()
                .fill(
                    LinearGradient(
                        colors: iconColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: notification.iconName)
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                )
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(notification.message)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                    .lineLimit(3)
                
                Text(timeAgo(from: notification.timestamp))
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Unread indicator
            if !notification.isRead {
                Circle()
                    .fill(Color.green)
                    .frame(width: 10, height: 10)
            }
        }
        .padding(16)
        .background(notification.isRead ? Color.clear : Color.green.opacity(0.05))
    }
    
    private var iconColors: [Color] {
        switch notification.type {
        case .like:
            return [Color.pink, Color.red]
        case .comment:
            return [Color.blue, Color.cyan]
        case .follow:
            return [Color.green, Color.blue]
        }
    }
    
    private func timeAgo(from date: Date) -> String {
        let components = Calendar.current.dateComponents([.second, .minute, .hour, .day, .weekOfYear], from: date, to: Date())
        
        if let week = components.weekOfYear, week > 0 {
            return week == 1 ? "1 week ago" : "\(week) weeks ago"
        } else if let day = components.day, day > 0 {
            return day == 1 ? "1 day ago" : "\(day) days ago"
        } else if let hour = components.hour, hour > 0 {
            return hour == 1 ? "1 hour ago" : "\(hour) hours ago"
        } else if let minute = components.minute, minute > 0 {
            return minute == 1 ? "1 minute ago" : "\(minute) minutes ago"
        } else {
            return "Just now"
        }
    }
}
