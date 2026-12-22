//
//  AuthService.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 10/20/26.
//

import Foundation
import WebKit
struct AuthRequestLogin: Codable {
    let username: String
    let password: String
}
struct AuthRequestRegistration: Codable {
    let name: String
    let username: String
    let password: String
//    let confirmPassword: String
}
struct AuthResponse: Codable {
    let jwt: String
    let username: String?
}
struct MessageResponse: Codable {
    let message: String
}
enum AuthError: LocalizedError {
    case server(String)
    var errorDescription: String? {
        switch self { case .server(let msg): msg }
    }
}
class AuthService {
    private let baseURL = URL(string: "http://localhost:8080/auth")!
    
    func login(email: String, password: String) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("/login"))
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = AuthRequestLogin(username: email, password: password)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard (200...299).contains(http.statusCode) else {
           throw AuthError.server(MessageHelper.message(from: data) ?? "Login failed (\(http.statusCode)).")
       }

       do {
           return try JSONDecoder().decode(AuthResponse.self, from: data).jwt
       } catch {
           throw AuthError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
       }
    }
    func register(name: String,
                  email: String,
                  password: String) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("/register"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = AuthRequestRegistration(name: name,
                   username: email,
                   password: password)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        #if DEBUG
        print("REGISTER", http.statusCode, String(data: data, encoding: .utf8) ?? "")
        #endif

        guard (200...299).contains(http.statusCode) else {
            throw AuthError.server(MessageHelper.message(from: data) ?? "Registration failed (\(http.statusCode)).")
        }

        return MessageHelper.message(from: data)
            ?? "Verification email sent to \(email). Check your inbox to activate your account."
   }


    
    
}
