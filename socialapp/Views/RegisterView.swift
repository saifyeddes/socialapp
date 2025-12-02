import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var auth: AuthController
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?
    @State private var usernameError: String?
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var showErrors = false
    
    enum Field {
        case username, email, password
    }
    
    private var isFormValid: Bool {
        validateUsername() == nil && validateEmail() == nil && validatePassword() == nil
    }
    
    private func validateUsername() -> String? {
        if username.isEmpty {
            return "Username is required"
        }
        if username.count < 3 {
            return "Username must be at least 3 characters"
        }
        if !username.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" }) {
            return "Only letters, numbers and underscore allowed"
        }
        return nil
    }
    
    private func validateEmail() -> String? {
        if email.isEmpty {
            return "Email is required"
        }
        let emailRegex = "^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES[c] %@", emailRegex)
        if !emailPredicate.evaluate(with: email) {
            return "Please enter a valid email"
        }
        return nil
    }
    
    private func validatePassword() -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        if !password.contains(where: { $0.isNumber }) {
            return "Password must contain at least one number"
        }
        if !password.contains(where: { $0.isUppercase }) {
            return "Password must contain at least one uppercase letter"
        }
        return nil
    }
    
    private func handleRegister() {
        showErrors = true
        usernameError = validateUsername()
        emailError = validateEmail()
        passwordError = validatePassword()
        
        if isFormValid {
            auth.register(username: username, email: email, password: password)
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.purple, Color.pink, Color.orange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Back button
                    HStack {
                        Button(action: {
                            withAnimation {
                                auth.showRegister = false
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Back")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.2))
                            )
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 10)
                    
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "person.crop.circle.badge.plus")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                        }
                        
                        Text("Create Account")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Join our community today")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.bottom, 10)
                    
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
                        
                        // Email field
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                    .frame(width: 20)
                                
                                TextField("", text: $email)
                                    .placeholder(when: email.isEmpty) {
                                        Text("Email")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .foregroundColor(.white)
                                    .autocapitalization(.none)
                                    .keyboardType(.emailAddress)
                                    .autocorrectionDisabled()
                                    .focused($focusedField, equals: .email)
                                    .onChange(of: email) { _ in
                                        if showErrors {
                                            emailError = validateEmail()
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
                                                showErrors && emailError != nil ? Color.red :
                                                focusedField == .email ? Color.white : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                            )
                            
                            if showErrors, let error = emailError {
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
                        
                        // Terms text
                        Text("By creating an account, you agree to our Terms of Service and Privacy Policy")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                    .padding(.horizontal, 32)
                    
                    // Create Account Button
                    Button(action: handleRegister) {
                        HStack(spacing: 12) {
                            if auth.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .purple))
                            } else {
                                Text("Create Account")
                                    .font(.system(size: 18, weight: .semibold))
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.purple)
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
                    
                    Spacer()
                        .frame(height: 40)
                }
            }
        }
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
            .environmentObject(AuthController())
    }
}
