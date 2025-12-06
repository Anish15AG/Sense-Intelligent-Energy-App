//
//  SavingsViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Kiro on 06/12/25.
//

import Foundation
import Combine

class SavingsViewModel: ObservableObject {
    @Published var savingsData: SavingsData
    
    init() {
        self.savingsData = Self.loadMockSavingsData()
    }
    
    private static func loadMockSavingsData() -> SavingsData {
        let weeklyTrend = [
            DailySavings(day: "Mon", amount: 12),
            DailySavings(day: "Tue", amount: 18),
            DailySavings(day: "Wed", amount: 9),
            DailySavings(day: "Thu", amount: 22),
            DailySavings(day: "Fri", amount: 15),
            DailySavings(day: "Sat", amount: 0),
            DailySavings(day: "Sun", amount: 38)
        ]
        
        let breakdown: [ApplianceType: Double] = [
            .airConditioner: 72.0,
            .washingMachine: 22.0,
            .waterGeyser: 20.35
        ]
        
        return SavingsData(
            totalSavings: 114.35,
            breakdown: breakdown,
            weeklyTrend: weeklyTrend,
            co2Avoided: 86.0
        )
    }
}
