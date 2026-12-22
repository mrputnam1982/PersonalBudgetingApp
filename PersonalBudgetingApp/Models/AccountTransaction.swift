//
//  AccountTransaction.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/10/26.
//

import Foundation
enum EntryType: String, Encodable, Decodable {
    case debit = "DEBIT"
    case credit = "CREDIT"
}
struct AccountTransaction: Decodable, Encodable, Identifiable {
    let transactionId: String
    let userId: String
    let plaidItemId: String
    let accountId: String
    let amount: Decimal
    let type: EntryType
    let currency: String
    let date: Date
    let authorizedDate: Date?
    let pending: Bool
    let pendingTransactionId: String?
    let merchantName: String
    let name: String
    let categoryPrimary: String
    let categoryDetailed: String?
    let paymentChannel: String
    let logoUrl: String?

    var id: String { transactionId }
}
