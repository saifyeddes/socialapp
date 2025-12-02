import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

class FirebaseManager: ObservableObject {
    static let shared = FirebaseManager()
    
    let auth: Auth
    let firestore: Firestore
    
    private init() {
        // Firebase is configured in the App file
        self.auth = Auth.auth()
        self.firestore = Firestore.firestore()
    }
}
