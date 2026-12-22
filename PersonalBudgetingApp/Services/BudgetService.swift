//
//  BudgetService.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 11/23/26.
//

import Foundation
import WebKit


struct LinkedAccountDTO: Encodable { let name: String; let mask: String? }

struct ExchangeBody: Encodable {
    let publicToken: String
    let institutionId: String
    let institutionName: String
    let accounts: [LinkedAccountDTO]
}
struct BudgetServiceResponse: Codable {
    let linkToken: String
}

struct IdMapResponse: Decodable {
    let idMap: [String : String]
}
enum BudgetServiceError: LocalizedError {
    case server(String)
    var errorDescription: String? {
        switch self { case .server(let msg): msg }
    }
}

class BudgetService {
    private let baseURL = URL(string: "http://localhost:8080/plaid")!
//    private let jwt = KeychainHelper.read("jwt")!
    private var jwt = ""
    enum APIError: Error { case unauthorized, badResponse(Int) }
    private let auth: AuthViewModel
    init(auth: AuthViewModel) {
        self.auth = auth
    }
    func send(_ request: URLRequest) async throws -> Data {

        
        guard let token = auth.token else {
                throw APIError.unauthorized          // logged out: don't hit the server
            }
        
        var request = request
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1

        if status == 401 || status == 403 {
            //            await auth.logout()
            let isExpired = JWT.isExpired(auth.token ?? "")
            if(isExpired) {
                auth.logout(reason: "Session expired, please login again")
                throw APIError.unauthorized
            }
        }
        guard (200...299).contains(status) else { throw APIError.badResponse(status) }
        return data
    }
    func syncAccountTransactions(itemId: String) async throws -> SyncResultDTO{
        var request = URLRequest(url: baseURL.appendingPathComponent("/transactions/" + itemId + "/sync"))

        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
//        request.httpBody = try JSONEncoder().encode(payload)
        
        let data = try await send(request)
//        print("status:", (response as? HTTPURLResponse)?.statusCode ?? -1)
//        print(String(data: data, encoding: .utf8)?.prefix(500) ?? "no body")
        
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
//        print("sycnTrans status:", http.statusCode)
//        print("syncTrans body:", String(data: data, encoding: .utf8) ?? "<non-UTF8>")
////
//        guard (200...299).contains(http.statusCode) else {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Sync transactions Failed (\(http.statusCode)).")
//        }
//        
        do {
            return try JSONDecoder.api.decode(SyncResultDTO.self, from: data)
        } catch {
            print("DECODE ERROR:", error)   // names the exact field and reason
            throw error
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
        }
    }
    func getAccountTransactions(itemId: String, accountId: String) async throws -> [AccountTransaction] {
        var request = URLRequest(url: baseURL.appendingPathComponent("/transactions/getAllForAccount"))

        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        let payload = ["itemId": itemId, "accountId": accountId]
        request.httpBody = try JSONEncoder().encode(payload)
        
//        let (data, response) = try await URLSession.shared.data(for: request)
        let data = try await send(request)
//        print("status:", (response as? HTTPURLResponse)?.statusCode ?? -1)
//        print(String(data: data, encoding: .utf8)?.prefix(500) ?? "no body")
        
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
//        print("get Trans status:", http.statusCode)
//        print("get Trans body:", String(data: data, encoding: .utf8) ?? "<non-UTF8>")
//
//        guard (200...299).contains(http.statusCode) else {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Get Account Transactions Failed (\(http.statusCode)).")
//        }
        
        do {
            return try JSONDecoder.api.decode([AccountTransaction].self, from: data)
        } catch {
            print("DECODE ERROR:", error)   // names the exact field and reason
            throw error
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
        }
    }
    func getAccountSnapshots(itemId: String, accountId: String) async throws -> [AccountSnapshot] {
        var request = URLRequest(url: baseURL.appendingPathComponent("/accounts/getSnapshots"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        let payload = ["itemId": itemId, "accountId": accountId]
        request.httpBody = try JSONEncoder().encode(payload)
        
        let data = try await send(request)
        
//        let (data, response) = try await URLSession.shared.data(for: request)
//        print("status:", (response as? HTTPURLResponse)?.statusCode ?? -1)
//        print(String(data: data, encoding: .utf8)?.prefix(500) ?? "no body")
//        
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
////        print("getIds status:", http.statusCode)
////        print("getIds body:", String(data: data, encoding: .utf8) ?? "<non-UTF8>")
////
//        guard (200...299).contains(http.statusCode) else {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Get Account Snapshots Failed (\(http.statusCode)).")
//        }
        
        do {
            return try JSONDecoder.api.decode([AccountSnapshot].self, from: data)
        } catch {
            print("DECODE ERROR:", error)   // names the exact field and reason
            throw error
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
        }
    }
    func getIds() async throws -> [String: String] {
        var request = URLRequest(url: baseURL.appendingPathComponent("/items"))

        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        let data = try await send(request)
        
//        let (data, response) = try await URLSession.shared.data(for: request)
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
////        print("getIds status:", http.statusCode)
////        print("getIds body:", String(data: data, encoding: .utf8) ?? "<non-UTF8>")
////        
//        guard (200...299).contains(http.statusCode) else {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Update Ids Failed (\(http.statusCode)).")
//        }
        
        do {
            return try JSONDecoder.api.decode([String:String].self, from: data)
        } catch {
            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
        }
    }
    
    func getAccounts() async throws -> [Account] {
        var request = URLRequest(url: baseURL.appendingPathComponent("/accounts/getAll"))
        
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        
        let data = try await send(request)
        
//        let (data, response) = try await URLSession.shared.data(for: request)
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
////        print("getIds status:", http.statusCode)
////        print("getIds body:", String(data: data, encoding: .utf8) ?? "<non-UTF8>")
////
//        guard (200...299).contains(http.statusCode) else {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Get All Accounts Failed (\(http.statusCode)).")
//        }
//        
        do {
            return try JSONDecoder.api.decode([Account].self, from: data)
        } catch {
            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
        }
    }
    
    func createLinkToken() async throws -> String {
        jwt = KeychainHelper.read("authToken")!
        var request = URLRequest(url: baseURL.appendingPathComponent("/link-token"))
        request.httpMethod = "POST"
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        
        let data = try await send(request)
        
//        let (data, response) = try await URLSession.shared.data(for: request)
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
//        
//        guard (200...299).contains(http.statusCode) else {
//           throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Link Token Retrieval Failed (\(http.statusCode)).")
//       }

       do {
           return try JSONDecoder.api.decode(BudgetServiceResponse.self, from: data).linkToken
       } catch {
           throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Unexpected response from the server.")
       }
    }
    
    func exchange(body: ExchangeBody) async throws -> String{
        var request = URLRequest(url: baseURL.appendingPathComponent("/exchange"))
        jwt = KeychainHelper.read("authToken")!
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(jwt)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(body)
        
        let data = try await send(request)
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//        
//        guard let http = response as? HTTPURLResponse else {
//            throw URLError(.badServerResponse)
//        }
//        if(http.statusCode == 409) {
//            throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Institution already linked")
//        }
//        guard (200...299).contains(http.statusCode) else {
//           throw BudgetServiceError.server(MessageHelper.message(from: data) ?? "Token Exchange Failed (\(http.statusCode)).")

       return "Token Exchange Successful"
    }
}
