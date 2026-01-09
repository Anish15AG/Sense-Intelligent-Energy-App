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
    case week = "This Week"
    case month = "This Month"
    case year = "This Year"
    
    var id: String { rawValue }
}

class SavingsViewModel: ObservableObject {
    // MARK: Published Properties
    @Published var savingsData: SavingsData
    @Published var selectedTimeRange: TimeRange = .month
    @Published var lastUpdated: Date = Date()
    
    // Dependency
    private var appliancesViewModel: AppliancesViewModel?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: Initialization
    init(appliancesViewModel: AppliancesViewModel? = nil) {
        // Load initial data
        self.savingsData = SavingsViewModel.loadFixedData(for: .month)
        
        if let vm = appliancesViewModel {
            self.appliancesViewModel = vm
        }
    }
    
    // MARK: - Actions
    
    func changeTimeRange(to range: TimeRange) {
        selectedTimeRange = range
        // Simulate a "Refresh"
        withAnimation {
            self.savingsData = SavingsViewModel.loadFixedData(for: range)
            self.lastUpdated = Date()
        }
    }
    
    func refreshData() {
        lastUpdated = Date()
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
    private static func loadFixedData(for range: TimeRange) -> SavingsData {
        let trend: [DailySavings]
        let total: Double
        
        switch range {
        case .week:
            total = 45.50
            trend = [
                DailySavings(day: "Mon", amount: 15.50),
                DailySavings(day: "Tue", amount: 12.00),
                DailySavings(day: "Wed", amount: 18.00)
            ]
        case .month:
            total = 159.35
            trend = [
                DailySavings(day: "Week 1", amount: 35.50),
                DailySavings(day: "Week 2", amount: 42.00),
                DailySavings(day: "Week 3", amount: 38.25),
                DailySavings(day: "Week 4", amount: 43.60)
            ]
        case .year:
            total = 1850.00
            trend = [
                DailySavings(day: "Jan", amount: 120),
                DailySavings(day: "Feb", amount: 135),
                DailySavings(day: "Mar", amount: 150),
                DailySavings(day: "Apr", amount: 140),
                DailySavings(day: "May", amount: 160),
                DailySavings(day: "Jun", amount: 180)
            ]
        }
        
        // Static breakdown for now
        let breakdown: [ApplianceType: Double] = [
            .airConditioner: total * 0.6,
            .washingMachine: total * 0.15,
            .waterGeyser: total * 0.1,
            .refrigerator: total * 0.15,
        ]
        
        return SavingsData(
            totalSavings: total,
            breakdown: breakdown,
            weeklyTrend: trend,
            co2Avoided: total * 0.12
        )
    }
}
