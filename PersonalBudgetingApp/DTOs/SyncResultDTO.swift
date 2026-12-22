//
//  SyncResultDTO.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/11/26.
//

import Foundation

struct SyncResultDTO: Decodable, Encodable {
    let added: Int
    let modified: Int
    let removed: Int
}
