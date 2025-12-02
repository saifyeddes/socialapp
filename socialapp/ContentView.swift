//
//  ContentView.swift
//  socialapp
//
//  Created by Maalej Ahmed on 30/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var auth = AuthController()

    var body: some View {
        Group {
            if !auth.isOnboardingSeen {
                OnboardingView()
                    .environmentObject(auth)
            } else if auth.isAuthenticated {
                // Main app with bottom navigation
                MainTabView()
                    .environmentObject(auth)
            } else if auth.showRegister {
                RegisterView()
                    .environmentObject(auth)
            } else {
                LoginView()
                    .environmentObject(auth)
            }
        }
        .animation(.default, value: auth.isOnboardingSeen)
        .animation(.default, value: auth.isAuthenticated)
        .animation(.default, value: auth.showRegister)
    }
}

#Preview {
    ContentView()
}
