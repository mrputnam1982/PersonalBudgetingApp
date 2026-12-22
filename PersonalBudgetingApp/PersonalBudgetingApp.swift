//
//  PersonalBudgetingAppApp.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 9/19/26.
//

import SwiftUI
import SwiftData

@main
struct PersonalBudgetingApp: App {
    @State private var auth: AuthViewModel
    @State private var plaid : PlaidLinkViewModel
    
    init() {
        let auth = AuthViewModel()
        _auth = State(initialValue: auth)
        _plaid = State(initialValue: PlaidLinkViewModel(auth: auth))
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if(auth.isAuthenticated && auth.isLoggedIn) {
                ContentView()
            }
            else {
                LoginAndRegistrationView()
            }
        }.environment(auth)
            .environment(plaid)
            .modelContainer(sharedModelContainer)
            .onChange(of: auth.isLoggedIn, { _, loggedIn in
                if !loggedIn {
                    plaid.reset()
                }
                
            })
    }
}
