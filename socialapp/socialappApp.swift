//
//  socialappApp.swift
//  socialapp
//
//  Created by Maalej Ahmed on 30/11/2025.
//

import SwiftUI
import FirebaseCore

@main
struct socialappApp: App {
    
    init() {
        // Configure Firebase when app launches
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
