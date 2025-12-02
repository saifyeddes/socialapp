import Foundation
import Combine
import SwiftUI
import FirebaseAuth

final class AuthController: ObservableObject {
    @Published var isOnboardingSeen: Bool = UserDefaults.standard.bool(forKey: "isOnboardingSeen")
    @Published var isAuthenticated: Bool = false
    @Published var showRegister: Bool = false
    @Published var currentUser: User? = nil
    @Published var authError: String? = nil
    @Published var isLoading: Bool = false
    
    private let auth = Auth.auth()
    
    init() {
        // Check if user is already logged in
        if let firebaseUser = auth.currentUser {
            self.currentUser = User(
                username: firebaseUser.displayName ?? firebaseUser.email?.components(separatedBy: "@").first ?? "User",
                email: firebaseUser.email
            )
            self.isAuthenticated = true
        }
    }

    func completeOnboarding() {
        isOnboardingSeen = true
        UserDefaults.standard.set(true, forKey: "isOnboardingSeen")
    }

    func login(username: String, password: String) {
        authError = nil
        isLoading = true
        
        // For Firebase, we need email, so we'll append a domain if it's just username
        let email = username.contains("@") ? username : "\(username)@socialapp.com"
        
        auth.signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.authError = error.localizedDescription
                    print("Login error: \(error.localizedDescription)")
                    return
                }
                
                if let firebaseUser = result?.user {
                    self?.currentUser = User(
                        username: firebaseUser.displayName ?? username,
                        email: firebaseUser.email
                    )
                    self?.isAuthenticated = true
                    
                    // Ensure user profile exists in Firestore
                    UsersManager.shared.createOrUpdateUserProfile(
                        userId: firebaseUser.uid,
                        username: firebaseUser.displayName ?? username,
                        email: firebaseUser.email
                    )
                }
            }
        }
    }

    func register(username: String, email: String, password: String) {
        authError = nil
        isLoading = true
        
        auth.createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.authError = error.localizedDescription
                    print("Registration error: \(error.localizedDescription)")
                    return
                }
                
                if let firebaseUser = result?.user {
                    // Update display name
                    let changeRequest = firebaseUser.createProfileChangeRequest()
                    changeRequest.displayName = username
                    changeRequest.commitChanges { error in
                        if let error = error {
                            print("Error updating profile: \(error.localizedDescription)")
                        }
                    }
                    
                    // Create user profile in Firestore
                    UsersManager.shared.createOrUpdateUserProfile(
                        userId: firebaseUser.uid,
                        username: username,
                        email: email
                    )
                    
                    self?.currentUser = User(
                        username: username,
                        email: email
                    )
                    self?.isAuthenticated = true
                    self?.showRegister = false
                }
            }
        }
    }

    func logout() {
        do {
            try auth.signOut()
            currentUser = nil
            isAuthenticated = false
            authError = nil
        } catch {
            authError = error.localizedDescription
            print("Logout error: \(error.localizedDescription)")
        }
    }
}
