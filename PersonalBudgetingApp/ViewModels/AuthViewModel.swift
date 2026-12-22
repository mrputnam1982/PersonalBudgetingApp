//
//  AuthViewModel.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 10/20/26.
//
import SwiftUI
import Observation
@Observable
@MainActor
final class AuthViewModel {
    var name = ""
    var email = ""
    var password = ""
    var confirmPassword = ""
    var errorMessage: String?
    var isAuthenticated : Bool {token != nil}
    var isLoading = false
    var infoMessage: String?
    var logoutReason : String?
    private let authService = AuthService()
    
    private static let tokenKey = "authToken"
    
    var token: String? = KeychainHelper.read(AuthViewModel.tokenKey) {
        didSet {
            if let token {
                KeychainHelper.save(token, for: Self.tokenKey)
            } else {
                KeychainHelper.delete(Self.tokenKey)
            }
        }
    }
    
    var failedRules: [PasswordRule] {
        PasswordRule.allCases.filter{!$0.isSatisfied(by: password)}
    }
    var passwordsMatch: Bool {
        !confirmPassword.isEmpty && confirmPassword == password
    }
    var isEmailValid: Bool {
        email.contains("@") && email.contains(".")
    }
    var canRegister: Bool {
        !name.isEmpty &&
        isEmailValid &&
        failedRules.isEmpty &&
        passwordsMatch
    }
    var canLogin: Bool {
        isEmailValid &&
        !password.isEmpty
    }
    var isLoggedIn: Bool {
        guard let token else { return false }
        return !JWT.isExpired(token)
        
    }
    func login() async {
        isLoading = true
        errorMessage = nil
        infoMessage = nil
        logoutReason = nil
        defer { isLoading = false }
        
        do {
            token = try await authService.login(email: email, password: password)
            password = ""
            // Save token securely (e.g., Keychain)
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func logout(reason: String? = nil) {
            
            token = nil          // removed from Keychain; app switches back to the login screen\
            
            KeychainHelper.delete(AuthViewModel.tokenKey)
            email = ""
            password = ""
            logoutReason = reason
        }
    
    func register() async {
        isLoading = true
        errorMessage = nil
        infoMessage = nil
//        if(canRegister) {
//            errorMessage = "Confirmation password does not match password"
//            return
//        }
        defer { isLoading = false }
        
        do {
            infoMessage = try await authService.register(name: name,
                                                       email: email,
                                                       password: password)
            password = ""
            confirmPassword = ""
            // Save token securely (e.g., Keychain)
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

//
//#Preview {
//    AuthViewModel()
//}
