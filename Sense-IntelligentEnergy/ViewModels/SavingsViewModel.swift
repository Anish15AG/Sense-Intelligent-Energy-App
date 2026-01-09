//
//  SavingsViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish on 06/12/25.
//

import Foundation
import Combine
import SwiftUI

enum TimeRange: String, CaseIterable, Identifiable {
    case week = "1W"
    case month = "1M"
    case threeMonths = "3M"
    case sixMonths = "6M"
    case year = "1Y"
    
    var id: String { rawValue }
}

class SavingsViewModel: ObservableObject {
    // MARK: Published Properties
    @Published var savingsData: SavingsData
    @Published var selectedTimeRange: TimeRange = .month
    @Published var lastUpdated: Date = Date()
    @Published var isRefreshing: Bool = false
    @Published var comparisonText: String = "₹0 vs last period"
    
    private var appliancesViewModel: AppliancesViewModel?
    
    // MARK: Initialization
    init(appliancesViewModel: AppliancesViewModel? = nil) {
        self.savingsData = SavingsViewModel.loadFixedData(for: .month).data
        self.comparisonText = SavingsViewModel.loadFixedData(for: .month).comparison
        self.appliancesViewModel = appliancesViewModel
    }
    
    // MARK: - Actions
    
    func changeTimeRange(to range: TimeRange) {
        selectedTimeRange = range
        withAnimation {
            let result = SavingsViewModel.loadFixedData(for: range)
            self.savingsData = result.data
            self.comparisonText = result.comparison
        }
    }
    
    func refreshData() async {
        DispatchQueue.main.async { self.isRefreshing = true }
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        DispatchQueue.main.async {
            self.lastUpdated = Date()
            let result = SavingsViewModel.loadFixedData(for: self.selectedTimeRange)
            self.savingsData = result.data
            self.comparisonText = result.comparison
            self.isRefreshing = false
        }
    }
    
    // MARK: - Helpers
    func color(for type: ApplianceType) -> Color {
        switch type {
        case .airConditioner: return .cyan
        case .washingMachine: return .blue
        case .waterGeyser: return .orange
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .smartLights: return .yellow
        case .evCharger: return .green
        case .ceilingFan: return .teal
        case .robotVacuum: return .mint
        case .desktop: return .blue
        case .smartLock: return .gray
        case .securityCamera: return .red
        case .wifiHub: return .secondary
        case .thermostat: return .orange
        }
    }
    
    func percentage(for amount: Double) -> Double {
        guard savingsData.totalSavings > 0 else { return 0 }
        return amount / savingsData.totalSavings
    }
    
    // MARK: - Dynamic Mock Data Generator
    private static func loadFixedData(for range: TimeRange) -> (data: SavingsData, comparison: String) {
        let trend: [DailySavings]
        let total: Double
        let comparison: String
        
        switch range {
        case .week:
            total = 45.50
            comparison = "+₹12.50 vs last week"
            trend = [
                DailySavings(day: "Mon", amount: 12.0),
                DailySavings(day: "Tue", amount: 8.5),
                DailySavings(day: "Wed", amount: 15.0),
                DailySavings(day: "Thu", amount: 4.0),
                DailySavings(day: "Fri", amount: 6.0)
            ]
        case .month:
            total = 159.35
            comparison = "+₹32.00 vs last month"
            trend = [
                DailySavings(day: "W1", amount: 35.5),
                DailySavings(day: "W2", amount: 42.0),
                DailySavings(day: "W3", amount: 38.2),
                DailySavings(day: "W4", amount: 43.6)
            ]
        case .threeMonths:
            total = 480.00
            comparison = "+₹110 vs last quarter"
            trend = [
                DailySavings(day: "Nov", amount: 140),
                DailySavings(day: "Dec", amount: 160),
                DailySavings(day: "Jan", amount: 180)
            ]
        case .sixMonths:
            total = 920.00
            comparison = "+₹205 vs previous 6m"
            trend = [
                DailySavings(day: "Aug", amount: 130),
                DailySavings(day: "Sep", amount: 145),
                DailySavings(day: "Oct", amount: 140),
                DailySavings(day: "Nov", amount: 160),
                DailySavings(day: "Dec", amount: 175),
                DailySavings(day: "Jan", amount: 170)
            ]
        case .year:
            total = 1850.00
            comparison = "+₹450 vs last year"
            trend = [
                DailySavings(day: "Q1", amount: 400),
                DailySavings(day: "Q2", amount: 450),
                DailySavings(day: "Q3", amount: 500),
                DailySavings(day: "Q4", amount: 500)
            ]
        }
        
        let breakdown: [ApplianceType: Double] = [
            .airConditioner: total * 0.55,
            .washingMachine: total * 0.15,
            .waterGeyser: total * 0.1,
            .refrigerator: total * 0.2,
        ]
        
        let data = SavingsData(
            totalSavings: total,
            breakdown: breakdown,
            weeklyTrend: trend,
            co2Avoided: total * 0.12
        )
        
        return (data, comparison)
    }
}
