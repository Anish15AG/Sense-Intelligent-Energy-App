//
//  SavingsViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Kiro on 06/12/25.
//

import Foundation
import Combine
import SwiftUI

class SavingsViewModel: ObservableObject {
    // MARK: Published Properties
    @Published var savingsData: SavingsData
    
    // MARK: Initialization
    init() {
        self.savingsData = SavingsViewModel.loadFixedData()
    }
    
    // MARK: Logic
    
    func color(for type: ApplianceType) -> Color {
        switch type {
        case .airConditioner: return .cyan
        case .washingMachine: return .blue
        case .waterGeyser: return .orange
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .smartLights: return .yellow
        }
    }
    
    func percentage(for amount: Double) -> Double {
        guard savingsData.totalSavings > 0 else { return 0 }
        return amount / savingsData.totalSavings
    }
    
    // MARK: Mock Data
    private static func loadFixedData() -> SavingsData {
        let trend = [
            DailySavings(day: "Mon", amount: 15.50),
            DailySavings(day: "Tue", amount: 12.00),
            DailySavings(day: "Wed", amount: 18.25),
            DailySavings(day: "Thu", amount: 14.00),
            DailySavings(day: "Fri", amount: 22.50),
            DailySavings(day: "Sat", amount: 35.75),
            DailySavings(day: "Sun", amount: 42.10)
        ]
        
        let breakdown: [ApplianceType: Double] = [
            .airConditioner: 85.20,
            .washingMachine: 12.00,
            .waterGeyser: 10.75,
            .refrigerator: 25.50,
        ]
        
        return SavingsData(
            totalSavings: 159.35,
            breakdown: breakdown,
            weeklyTrend: trend,
            co2Avoided: 12.5 //kg
        )
    }
}
