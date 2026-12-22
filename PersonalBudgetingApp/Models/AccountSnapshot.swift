//
//  AccountSnapshot.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/9/26.
//

import Foundation

struct AccountSnapshot: Decodable, Encodable, Identifiable, Equatable {
    let userId: String
    let plaidItemId: String
    let accountId: String
    let accountName: String
    let accountMask: String
    let accountSubtype: String
    let snapshotDate: Date
    let currentBalance: Decimal?
    let availableBalance: Decimal?
    let currency: String?

    var id: String { accountId }
}
