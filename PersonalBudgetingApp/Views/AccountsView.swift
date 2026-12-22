//
//  AccountsView.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 9/19/26.
//

import SwiftUI

struct AccountsView: View {
    @SwiftUI.Environment(PlaidLinkViewModel.self) private var model
    
    private func accountBalanceColor(for account: Account) -> Color {
        var balance: Double = 0.0
        if(account.type == "credit") {
            balance = -1 * (account.currentBalance ?? 0)
        }
        if(balance < 0) {return Color.red}
        else {return Color.green}
    }
    private func balanceColor(for amount: Double) -> Color {
        amount < 0 ? .red : .green
    }
    private func getTotalBalance(accounts: [Account]) -> Double {
        var total: Double = 0.0
        for account in accounts {
            if(account.type == "credit") {
                total -= account.currentBalance ?? 0
            } else {
                total += account.currentBalance ?? 0
            }
        }
        return total
    }
    // institution name → accounts at that institution
    var grouped: [String: [Account]] {
        Dictionary(grouping: model.accounts) { $0.institutionName ?? "Other" }
    }
    
    var institutions: [String] {
        grouped.keys.sorted()
    }
    var totalBalance: Double {
        getTotalBalance(accounts: model.accounts)
    }
    var body: some View {
        VStack{
            if model.didFinish {
                accountList
                totalRow
            }
            
            else {
                ProgressView("Loading...")
            }
       
        }.task { await model.getAllAccounts() }
    }
    private var accountList: some View {
        
        List {
            ForEach(institutions, id: \.self) { institution in
                Section(institution) {
                    ForEach(grouped[institution] ?? []) { account in
                        NavigationLink(value: account) {
                            AccountRow(account: account, color: accountBalanceColor(for: account))
                        
                        }
                    }
                }
            }
        }
        .navigationDestination(for: Account.self) { account in
                AccountBalanceLineChart(account: account,
                                        institutionName: account.institutionName ?? "Unknown")
        }
        .refreshable { await model.getAllAccounts() }
    }
    
    private var totalRow: some View {
        HStack {
            Text("Total balance")
            Spacer()
            Text(totalBalance, format: .currency(code: "USD"))
                .foregroundStyle(balanceColor(for: totalBalance))
        }
        .padding()
    }
}

struct AccountRow: View {
    let account: Account
    let color: Color

    var body: some View {
        HStack {
            Text(account.name)
            Spacer()
            Text(account.currentBalance ?? 0,
                 format: .currency(code: account.currency ?? "USD"))
                .foregroundStyle(color)
        }
    }
}

#Preview {
    AccountsView()
}
