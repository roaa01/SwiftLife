//
//  Auth.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
import FirebaseAuth

/// Authenticates a user with email and password.
func signInUser(email: String, password: String, completion: @escaping (Result<FirebaseAuth.User, Error>) -> Void) {
    Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
        if let error = error {
            completion(.failure(error))  // Failed login
            return
        }
        
        if let user = authResult?.user {
            completion(.success(user))   // Successful login
        } else {
            let error = NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown authentication error"])
            completion(.failure(error))
        }
    }
}
