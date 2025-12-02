import SwiftUI

struct CreatePostView: View {
    @StateObject private var postsManager = PostsManager.shared
    @State private var postContent = ""
    @State private var showSuccess = false
    @State private var errorMessage: String?
    @FocusState private var isTextEditorFocused: Bool
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.1), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("Create Post")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // Content
                VStack(spacing: 16) {
                    TextEditor(text: $postContent)
                        .frame(height: 200)
                        .padding(12)
                        .focused($isTextEditorFocused)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
                        )
                        .overlay(
                            Group {
                                if postContent.isEmpty {
                                    Text("What's on your mind?")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.top, 20)
                                        .padding(.leading, 16)
                                        .allowsHitTesting(false)
                                }
                            },
                            alignment: .topLeading
                        )
                    
                    // Error message
                    if let error = errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 14))
                            Text(error)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.red.opacity(0.9))
                        )
                    }
                    
                    Button(action: {
                        isTextEditorFocused = false
                        errorMessage = nil
                        
                        postsManager.createPost(content: postContent) { success, error in
                            if success {
                                withAnimation {
                                    showSuccess = true
                                    postContent = ""
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                        withAnimation {
                                            showSuccess = false
                                        }
                                    }
                                }
                            } else {
                                errorMessage = error ?? "Failed to create post"
                            }
                        }
                    }) {
                        HStack(spacing: 12) {
                            if postsManager.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                Text("Posting...")
                                    .font(.system(size: 18, weight: .semibold))
                            } else {
                                Text("Post")
                                    .font(.system(size: 18, weight: .semibold))
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.purple, Color.pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .purple.opacity(0.3), radius: 20, y: 10)
                        )
                    }
                    .disabled(postContent.isEmpty || postsManager.isLoading)
                    .opacity(postContent.isEmpty || postsManager.isLoading ? 0.5 : 1.0)
                }
                .padding(.horizontal, 20)
                
                if showSuccess {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.green)
                        
                        Text("Post created successfully!")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green.opacity(0.1))
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                Spacer()
            }
        }
    }
}
