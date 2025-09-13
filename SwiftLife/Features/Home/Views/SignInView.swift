//
//  SignInView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 30/08/2025.
//

import SwiftUI

// MARK: - User Model
struct AppUser {
    let email: String
    let name: String
}
// MARK: - Authentication Result
enum AuthResult {
    case success(AppUser)
    case failure(String)
}

// MARK: - Authentication Manager
class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: AppUser?
    
    func signOut() {
        isAuthenticated = false
        currentUser = nil
    }
}

// MARK: - Sign In View
struct SignInView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var emailError = ""
    @State private var passwordError = ""
    @State private var generalError = ""
    @State private var isLoading = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color(red: 0.11, green: 0.11, blue: 0.11),
                        Color(red: 0.15, green: 0.15, blue: 0.15),
                        Color.black
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    
                    Spacer()
                    
                    // Main Content
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 16) {
                            // App Icon
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.purple, Color.pink],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 64, height: 64)
                                
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.white)
                                            .frame(width: 16, height: 16)
                                    )
                            }
                            
                            VStack(spacing: 8) {
                                Text("Welcome Back")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Sign in to continue with SwiftLife")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        // Form
                        VStack(spacing: 24) {
                            // Demo Credentials Info
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Demo Credentials:")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.blue)
                                
                                Text("📧 malak@swiftlife.com | 🔑 123456")
                                    .font(.system(size: 11))
                                    .foregroundColor(.blue.opacity(0.8))
                                
                                Text("📧 admin@swiftlife.com | 🔑 admin123")
                                    .font(.system(size: 11))
                                    .foregroundColor(.blue.opacity(0.8))
                            }
                            .padding(12)
                            .background(Color.blue.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            
                            // General Error
                            if !generalError.isEmpty {
                                Text(generalError)
                                    .font(.system(size: 14))
                                    .foregroundColor(.red)
                                    .padding(12)
                                    .background(Color.red.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                    )
                                    .cornerRadius(12)
                            }
                            
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email Address")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                
                                HStack {
                                    Image(systemName: "envelope")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    TextField("Enter your email", text: $email)
                                        .textFieldStyle(PlainTextFieldStyle())
                                        .foregroundColor(.white)
                                        .focused($focusedField, equals: .email)
                                        .autocapitalization(.none)
                                        .keyboardType(.emailAddress)
                                }
                                .padding(16)
                                .background(Color.white.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            emailError.isEmpty ? Color.white.opacity(0.2) : Color.red.opacity(0.5),
                                            lineWidth: 1
                                        )
                                )
                                .cornerRadius(12)
                                
                                if !emailError.isEmpty {
                                    Text(emailError)
                                        .font(.system(size: 12))
                                        .foregroundColor(.red.opacity(0.8))
                                }
                            }
                            
                            // Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                
                                HStack {
                                    Image(systemName: "lock")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    if showPassword {
                                        TextField("Enter your password", text: $password)
                                            .textFieldStyle(PlainTextFieldStyle())
                                            .foregroundColor(.white)
                                            .focused($focusedField, equals: .password)
                                    } else {
                                        SecureField("Enter your password", text: $password)
                                            .textFieldStyle(PlainTextFieldStyle())
                                            .foregroundColor(.white)
                                            .focused($focusedField, equals: .password)
                                    }
                                    
                                    Button(action: {
                                        showPassword.toggle()
                                    }) {
                                        Image(systemName: showPassword ? "eye.slash" : "eye")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(16)
                                .background(Color.white.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            passwordError.isEmpty ? Color.white.opacity(0.2) : Color.red.opacity(0.5),
                                            lineWidth: 1
                                        )
                                )
                                .cornerRadius(12)
                                
                                if !passwordError.isEmpty {
                                    Text(passwordError)
                                        .font(.system(size: 12))
                                        .foregroundColor(.red.opacity(0.8))
                                }
                            }
                            
                            // Forgot Password
                            HStack {
                                Spacer()
                                Button("Forgot Password?") {
                                    // Handle forgot password
                                    print("Forgot password tapped")
                                }
                                .font(.system(size: 14))
                                .foregroundColor(.purple)
                            }
                            
                            // Sign In Button
                            Button(action: {
                                handleSignIn()
                            }) {
                                HStack(spacing: 8) {
                                    if isLoading {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Sign In")
                                            .font(.system(size: 16, weight: .semibold))
                                        
                                        Image(systemName: "arrow.right")
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(16)
                                .background(
                                    LinearGradient(
                                        colors: [Color.purple, Color.pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .scaleEffect(isLoading ? 1.0 : 1.0)
                                .animation(.easeInOut(duration: 0.2), value: isLoading)
                            }
                            .disabled(isLoading)
                        }
                        .padding(.horizontal, 32)
                        
                        // Footer
                        VStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Text("Don't have an account?")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                
                                Button("Sign Up") {
                                    // Handle sign up
                                    print("Sign up tapped")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.purple)
                            }
                            
                            Text("By signing in, you agree to our Terms of Service and Privacy Policy")
                                .font(.system(size: 12))
                                .foregroundColor(.gray.opacity(0.7))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                }
            }
        }
        .background(Color.black)
        .onTapGesture {
            focusedField = nil // Dismiss keyboard
        }
    }
    
    // MARK: - Validation Functions
    private func validateEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func validateForm() -> Bool {
        emailError = ""
        passwordError = ""
        generalError = ""
        
        var isValid = true
        
        // Email validation
        if email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            emailError = "Email is required"
            isValid = false
        } else if !validateEmail(email) {
            emailError = "Please enter a valid email address"
            isValid = false
        }
        
        // Password validation
        if password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            passwordError = "Password is required"
            isValid = false
        } else if password.count < 6 {
            passwordError = "Password must be at least 6 characters"
            isValid = false
        }
        
        return isValid
    }
    
    // MARK: - Authentication Logic
    private func authenticateUser(email: String, password: String) -> AuthResult {
        let mockUsers: [(String, String, String)] = [
            ("malak@swiftlife.com", "123456", "Malak Awadallah"),
            ("admin@swiftlife.com", "admin123", "Admin User"),
            ("test@gmail.com", "password", "Test User")
        ]
        
        // Find user by email
        guard let userData = mockUsers.first(where: { $0.0.lowercased() == email.lowercased() }) else {
            return .failure("Email not found")
        }
        
        // Check password
        guard userData.1 == password else {
            return .failure("Incorrect password")
        }
        
        // Create user object
        let user = AppUser(email: userData.0, name: userData.2)
        return .success(user)
    }
    
    // MARK: - Handle Sign In
    private func handleSignIn() {
        guard validateForm() else { return }
        
        isLoading = true
        focusedField = nil // Dismiss keyboard
        
        // Simulate network delay using DispatchQueue instead of Task.sleep
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let authResult = self.authenticateUser(email: self.email, password: self.password)
            
            switch authResult {
            case .success(let user):
                self.authManager.currentUser = user
                self.authManager.isAuthenticated = true
                
                // Show success message
                print("Welcome back, \(user.name)! Redirecting to Tasks...")
                
                // In real app: Navigate to main screen
                // NavigationManager.shared.navigateToTasks()
                
            case .failure(let error):
                self.generalError = error
            }
            
            self.isLoading = false
        }
    }
}

// MARK: - Preview
struct SignInView_Previews: PreviewProvider {
    static var previews: some View {
        SignInView()
            .preferredColorScheme(.dark)
    }
}
