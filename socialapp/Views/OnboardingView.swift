import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var auth: AuthController
    @State private var page = 0
    
    private let pages = [
        (title: "Connect & Share", subtitle: "Join millions connecting with friends and family around the world", icon: "person.3.fill", colors: [Color.blue, Color.purple]),
        (title: "Share Your Story", subtitle: "Post photos, videos, and updates that matter to you", icon: "photo.stack.fill", colors: [Color.purple, Color.pink]),
        (title: "Discover More", subtitle: "Explore trending topics and connect with new people", icon: "sparkles", colors: [Color.pink, Color.orange])
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: pages[page].colors + [Color.black.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: page)
            
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        onboardingPage(
                            title: pages[index].title,
                            subtitle: pages[index].subtitle,
                            icon: pages[index].icon,
                            colors: pages[index].colors
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                VStack(spacing: 24) {
                    // Custom page indicator
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(page == index ? Color.white : Color.white.opacity(0.3))
                                .frame(width: page == index ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3), value: page)
                        }
                    }
                    .padding(.top, 20)
                    
                    HStack(spacing: 16) {
                        if page > 0 {
                            Button(action: {
                                withAnimation {
                                    page -= 1
                                }
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                    .frame(width: 50, height: 50)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Circle())
                            }
                            .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            withAnimation {
                                if page < pages.count - 1 {
                                    page += 1
                                } else {
                                    auth.completeOnboarding()
                                }
                            }
                        }) {
                            HStack(spacing: 12) {
                                Text(page < pages.count - 1 ? "Next" : "Get Started")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Image(systemName: page < pages.count - 1 ? "arrow.right" : "checkmark")
                                    .font(.headline)
                            }
                            .foregroundColor(pages[page].colors[0])
                            .padding(.horizontal, 32)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
                            )
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    @ViewBuilder
    private func onboardingPage(title: String, subtitle: String, icon: String, colors: [Color]) -> some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 20)
                
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
            }
            .padding(.bottom, 40)
            
            VStack(spacing: 16) {
                Text(title)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .lineSpacing(4)
            }
            
            Spacer()
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
            .environmentObject(AuthController())
    }
}
