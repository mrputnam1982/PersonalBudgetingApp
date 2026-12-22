//
//  MesageHelper.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 11/24/26.
//

import Foundation

enum MessageHelper {
    
    
    /// Reads a message from JSON {"message": ...} or a short plain-text body.
    public static func message(from data: Data) -> String? {
        if let json = try? JSONDecoder().decode(MessageResponse.self, from: data) {
            return json.message
        }
        guard let text = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty, text.count < 300, !text.hasPrefix("<") else { return nil }
        return text
    }
    
}
