import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthController
    @State private var username = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?
    @State private var usernameError: String?
    @State private var passwordError: String?
    @State private var showErrors = false
    
    enum Field {
        case username, password
    }
    
    private var isFormValid: Bool {
        validateUsername() == nil && validatePassword() == nil
    }
    
    private func validateUsername() -> String? {
        if username.isEmpty {
            return "Username is required"
        }
        if username.count < 3 {
            return "Username must be at least 3 characters"
        }
        return nil
    }
    
    private func validatePassword() -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        if password.count < 6 {
            return "Password must be at least 6 characters"
        }
        return nil
    }
    
    private func handleLogin() {
        showErrors = true
        usernameError = validateUsername()
        passwordError = validatePassword()
        
        if isFormValid {
            auth.login(username: username, password: password)
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue, Color.purple, Color.pink],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 60)
                    
                    // Logo/Icon
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .foregroundColor(.white)
                        }
                        
                        Text("Welcome Back")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Sign in to continue")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.bottom, 20)
                    
                    // Error message
                    if let error = auth.authError {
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
                        .padding(.horizontal, 32)
                    }
                    
                    VStack(spacing: 20) {
                        // Username field
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                    .frame(width: 20)
                                
                                TextField("", text: $username)
                                    .placeholder(when: username.isEmpty) {
                                        Text("Username")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .foregroundColor(.white)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                                    .focused($focusedField, equals: .username)
                                    .onChange(of: username) { _ in
                                        if showErrors {
                                            usernameError = validateUsername()
                                        }
                                    }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                showErrors && usernameError != nil ? Color.red :
                                                focusedField == .username ? Color.white : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                            )
                            
                            if showErrors, let error = usernameError {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .font(.system(size: 12))
                                    Text(error)
                                        .font(.system(size: 12, weight: .medium))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.red.opacity(0.9))
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                        
                        // Password field
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                    .frame(width: 20)
                                
                                SecureField("", text: $password)
                                    .placeholder(when: password.isEmpty) {
                                        Text("Password")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .foregroundColor(.white)
                                    .focused($focusedField, equals: .password)
                                    .onChange(of: password) { _ in
                                        if showErrors {
                                            passwordError = validatePassword()
                                        }
                                    }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                showErrors && passwordError != nil ? Color.red :
                                                focusedField == .password ? Color.white : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                            )
                            
                            if showErrors, let error = passwordError {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .font(.system(size: 12))
                                    Text(error)
                                        .font(.system(size: 12, weight: .medium))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.red.opacity(0.9))
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                        
                        // Forgot password
                        HStack {
                            Spacer()
                            Button("Forgot Password?") {
                                // Handle forgot password
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding(.horizontal, 32)
                    
                    // Sign In Button
                    Button(action: handleLogin) {
                        HStack(spacing: 12) {
                            if auth.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            } else {
                                Text("Sign In")
                                    .font(.system(size: 18, weight: .semibold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
                        )
                    }
                    .disabled(auth.isLoading)
                    .padding(.horizontal, 32)
                    .padding(.top, 10)
                    
                    // Divider
                    HStack(spacing: 16) {
                        Rectangle()
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 1)
                        Text("or")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.system(size: 14, weight: .medium))
                        Rectangle()
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 1)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 10)
                    
                    // Create Account Button
                    Button(action: {
                        withAnimation {
                            auth.showRegister = true
                        }
                    }) {
                        Text("Create New Account")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer()
                }
            }
        }
    }
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthController())
    }
}
