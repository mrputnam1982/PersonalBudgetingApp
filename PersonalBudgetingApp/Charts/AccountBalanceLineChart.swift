//
//  AccountBalanceLineChart.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/9/26.
//

import SwiftUI
import Charts
struct balanceByDate: Identifiable {
    let balance: Decimal
    let date: Date
    var id: Date {date}
}
struct AccountBalanceLineChart: View {
    @SwiftUI.Environment(PlaidLinkViewModel.self) private var model
    @State private var accountData: [AccountSnapshot] = []
    @State private var isLoading = true
    @State private var rawSelectedDate: Date?
    @State private var scrollPosition: Date = .now
   
    var account: Account
    
    var institutionName: String
    var accountBalancesByDate: [Date: Decimal] {
        Dictionary(
            accountData.map { snapshot in
                (Calendar.current.startOfDay(for: snapshot.snapshotDate),
                 (snapshot.currentBalance!))
            },
            uniquingKeysWith: {_, latest in latest}
        )
    }
    var accountChartPoints: [balanceByDate] {
        accountBalancesByDate
            .map{ balanceByDate(balance: $0.value, date: $0.key)}
            .sorted{$0.date < $1.date}
    }
    
    var selectedBalanceMetric: balanceByDate? {
        guard let rawSelectedDate else {
            return nil
        }
        return accountChartPoints.first {
            Calendar.current.isDate(rawSelectedDate, inSameDayAs: $0.date)
        }
    }
    var body: some View {
        VStack {
            Text(institutionName)
            Text(account.subtype!)
            if isLoading {
                ProgressView()
            } else if accountData.isEmpty {
                ContentUnavailableView("No history yet", systemImage: "chart.line.uptrend.xyaxis")
            } else {
                accountBalanceChart
                // your Chart { ... } using accountData
            }
        }.task {
            guard let itemId = account.itemId else { isLoading = false; return }
            accountData = await model.getAllSnapshotsForAccount(itemId: itemId, accountId: account.accountId)
            print(accountData)
            isLoading = false
        }
    }
    @ViewBuilder private var accountBalanceChart: some View {
        Chart{
            if let selectedBalanceMetric {
                RuleMark(x: .value("Selected Metric", selectedBalanceMetric.date, unit: .day)).foregroundStyle(Color.secondary.opacity(0.3)).offset(y: -10).annotation(position: .top,
                                                                                                                                                                      spacing: 0, overflowResolution: .init(x: .fit(to: .chart),y: .fit(to: .chart))){
                    annotationView
                }
            }

            ForEach(accountChartPoints) { point in
                LineMark(x: .value("Day", point.date, unit: .day), y: .value("Value", point.balance)).foregroundStyle(.indigo).interpolationMethod(.catmullRom).symbol(.circle)
            }
        }.chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: 60 * 60 * 24 * 30)
            .chartScrollPosition(x: $scrollPosition)
            .onAppear{
                if let last = accountChartPoints.last?.date {
                    scrollPosition = Calendar.current.date(byAdding: .day, value: -29, to: last) ?? last
                }
            }.frame(height: 400).chartXSelection(value: $rawSelectedDate).chartYScale(domain: .automatic()).chartXAxis{
                AxisMarks{
                    AxisValueLabel(format: .dateTime.month(.defaultDigits).day())
                }
            }.chartYAxis{
                currencyAxis
             }
    }
    private var currencyAxis: some AxisContent {
        AxisMarks { value in
            AxisGridLine()
            AxisValueLabel {
                if let amount = value.as(Decimal.self) {
                    Text(amount, format: .currency(code: account.currency ?? "USD").precision(.fractionLength(0)))
                }
            }
        }
    }
    @ViewBuilder private var annotationView: some View {
        if let point = selectedBalanceMetric {
            VStack(alignment: .leading) {
                Text(point.date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                    .font(.footnote.bold())
                    .foregroundStyle(.secondary)
                Text(point.balance, format: .currency(code: account.currency ?? "USD"))
                    .fontWeight(.heavy)
                    .foregroundStyle(Color.indigo)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.secondarySystemBackground))
                    .shadow(color: .secondary.opacity(0.3), radius: 2, x: 2, y: 2)
            )
        }
    }
}

#Preview {
    AccountBalanceLineChart(account: .sample, institutionName: "First Platypus")
}
