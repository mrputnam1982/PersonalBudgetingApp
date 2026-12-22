//
//  DayTranscationsView.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/12/26.
//

import SwiftUI

struct DayTransactionsView: View {
    let date: Date
    let transactions: [AccountTransaction]
    let currency: String

    private var total: Decimal {
        transactions.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        List {
            Section {
                ForEach(transactions) { txn in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(txn.merchantName ?? txn.name ?? "Transaction")
                            if let category: Optional = txn.categoryPrimary {
                                Text(category!.replacingOccurrences(of: "_", with: " ").capitalized)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Text(-txn.amount, format: .currency(code: currency))
                            .foregroundStyle(txn.amount > 0 ? .red : .green)
                    }
                }
            } footer: {
                HStack {
                    Text("Total")
                    Spacer()
                    Text(-total, format: .currency(code: currency))
                }
                .font(.headline)
            }
        }
        .navigationTitle(date.formatted(.dateTime.weekday(.wide).month().day()))
    }
}
