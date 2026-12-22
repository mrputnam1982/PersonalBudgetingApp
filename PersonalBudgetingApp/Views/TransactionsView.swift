//
//  TransactionsView.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/10/26.
//

import SwiftUI

struct TransactionsView: View {
    @SwiftUI.Environment(PlaidLinkViewModel.self) private var model
    @State private var transactions: [AccountTransaction] = []
//    @State private var selectedAccount: Account
    // selected account if there is one, otherwise the first account
    private var account: Account? {
        return model.selectedAccount ?? model.accounts.first
    }
    // institution name → accounts at that institution
    private var grouped: [String: [Account]] {
        Dictionary(grouping: model.accounts) { $0.institutionName ?? "Other" }
    }
    private var institutions: [String] {
        grouped.keys.sorted()
    }
    
    var body: some View {
        @Bindable var model = model
        VStack{
            if !model.accounts.isEmpty {
                Picker("Account", selection: $model.selectedAccount) {
                    ForEach(institutions, id: \.self) { institution in
                        Section(institution) {
                            
                            ForEach(grouped[institution] ?? []) { account in
                                Text(account.name).tag(Optional(account))
                            }
                        }
                    }
                }
                .pickerStyle(.menu)
                
//                List(transactions) {
//                    transaction in
//                    Text(transaction.name) // your transaction row
//                }
                let institutionName = account?.institutionName ?? "Unknown"
                let accountName = account?.name ?? "Unknown"
                TransactionsBarChart(transactions: transactions,
                                     institutionName: institutionName,
                                     accountName: accountName,
                                     currency: account?.currency ?? "USD")
            } else if model.didFinish {
                ContentUnavailableView("No accounts linked", systemImage: "creditcard")
            } else {
                ProgressView("Loading...")
            }
        }.task {
            await model.getAllAccounts()
            if model.selectedAccount == nil { model.selectedAccount = model.accounts.first }
        }.task(id: account?.accountId) {
            guard let account, let itemId = account.itemId else {return}
            let syncResults = await model.syncAllTransactionsForAccount(itemId: itemId)
            print(syncResults)
            transactions = await model.getAllTransactionsForAccount(itemId: itemId, accountId: account.accountId)
        }
    }
}

#Preview {
    TransactionsView().environment(PlaidLinkViewModel(auth: AuthViewModel()))
}
