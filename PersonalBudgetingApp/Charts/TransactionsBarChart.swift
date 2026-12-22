//
//  TranscactionsBarChart.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 12/11/26.
//

import SwiftUI
import Charts

struct txnBalanceByDate: Identifiable {
    let balance: Decimal
    let date: Date
    var id: Date {date}
}

struct TransactionsBarChart: View {
    var transactions: [AccountTransaction]
    var institutionName: String
    var accountName: String
    var currency: String
    @State private var scrollPosition: Date = .now
    @State private var rawSelectedDate: Date?
    @State private var tappedDay: Date?
    @State private var pinnedDate: Date?           // what the annotation shows
    private var selectedDay: txnBalanceByDate? {
        guard let pinnedDate else { return nil }
        return dailyTotals.first { Calendar.current.isDate(pinnedDate, inSameDayAs: $0.date) }
    }
    
    // sum of every transaction on each calendar day
    private var dailyTotals: [txnBalanceByDate] {
        Dictionary(
            transactions.map { (Calendar.current.startOfDay(for: $0.date), $0.amount) },
            uniquingKeysWith: +
        )
        .map { txnBalanceByDate(balance: $0.value, date: $0.key) }
        .sorted { $0.date < $1.date }
    }
    
    var body: some View {
        VStack{
            Text(institutionName)
                .font(.largeTitle)
                .padding()
            header
            chart
        }.padding(.horizontal)
        //            Text(accountName)
        //                .font(.body)
            .navigationDestination(item: $tappedDay) { day in
                DayTransactionsView(
                    date: day,
                    transactions: transactions.filter { Calendar.current.isDate($0.date, inSameDayAs: day) },
                    currency: currency
                )
            }
    }
        
    private var header: some View {
            VStack(alignment: .leading, spacing: 4) {
                if let selectedDay {
                    Text(selectedDay.date, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text(selectedDay.balance, format: .currency(code: currency))
                            .font(.title2.bold())
                            .foregroundStyle(.indigo)
                        Spacer()
                        Button("View transactions") { tappedDay = selectedDay.date }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                    }
                } else {
                    Text("Press and hold a bar to see that day")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 56)
        }

        private var chart: some View {
            Chart {
                ForEach(transactions) { txn in
                    BarMark(
                        x: .value("Date", txn.date, unit: .day),
                        y: .value("Amount", txn.amount),
                        width: .ratio(0.8)
                    )
                    .foregroundStyle(by: .value("Merchant", txn.merchantName ?? txn.name ?? "Other"))
                }

                if let selectedDay {
                    RuleMark(x: .value("Selected", selectedDay.date, unit: .day))
                        .foregroundStyle(Color.secondary.opacity(0.3))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) {
                    AxisValueLabel(format: .dateTime.month(.defaultDigits).day(), centered: true)
                }
            }
            .chartYAxis { currencyAxis }
            .chartXSelection(value: $rawSelectedDate)
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: 60 * 60 * 24 * 10)
            .chartScrollPosition(x: $scrollPosition)
            .frame(height: 400)
            .onChange(of: transactions.map(\.date).max(), initial: true) { _, latest in
                guard let latest else { return }
                scrollPosition = Calendar.current.date(byAdding: .day, value: -9, to: latest) ?? latest
            }
            .onChange(of: rawSelectedDate) { _, new in
                if let new { pinnedDate = new }
            }
            .onChange(of: scrollPosition) {
                pinnedDate = nil
                rawSelectedDate = nil
            }
            .simultaneousGesture(
                TapGesture(count: 2).onEnded {
                    if let selectedDay { tappedDay = selectedDay.date }
                }
            )
        }

        private var currencyAxis: some AxisContent {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel {
                    if let amount = value.as(Decimal.self) {
                        Text(amount, format: .currency(code: currency).precision(.fractionLength(0)))
                    }
                }
            }
        }
        @ViewBuilder private var annotationView: some View {
            if let point = selectedDay {
                Button {
                    tappedDay = point.date
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(point.date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                            .font(.footnote.bold())
                            .foregroundStyle(.secondary)
                        Text(point.balance, format: .currency(code: currency))
                            .fontWeight(.heavy)
                            .foregroundStyle(Color.indigo)
                        Text("View transactions ›")
                            .font(.caption2)
                            .foregroundStyle(.indigo)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.secondarySystemBackground))
                            .shadow(color: .secondary.opacity(0.3), radius: 2, x: 2, y: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }


#Preview {
    TransactionsBarChart(transactions: [],
                         institutionName: "Unknown",
                         accountName: "Bank",
                         currency: "USD")
}
