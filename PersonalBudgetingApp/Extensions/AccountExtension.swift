//
//  AccountExtension.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/9/26.
//

import Foundation

extension Account {
    static let sample = Account(
        accountId: "sample-checking",
        name: "Plaid Checking",
        mask: "0000",
        type: "depository",
        subtype: "checking",
        institutionName: "First Platypus Bank",
        itemId: "sample-item",
        currentBalance: 1250.75,
        availableBalance: 1200.00,
        currency: "USD"
    )
}
