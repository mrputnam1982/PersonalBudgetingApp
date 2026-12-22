//
//  Account.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/3/26.
//

import Foundation

struct Account: Decodable,
                Encodable,
                Identifiable,
                Equatable,
                Hashable {
    let accountId: String
    let name: String
    let mask: String?
    let type: String?
    let subtype: String?
    let institutionName: String?
    let itemId: String?
    let currentBalance: Double?
    let availableBalance: Double?
    let currency: String?

    var id: String { accountId }
}
