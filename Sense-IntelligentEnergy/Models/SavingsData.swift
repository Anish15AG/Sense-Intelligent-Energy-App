//
//  SavingsData.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import Foundation

struct DailySavings: Identifiable {
    let id = UUID()
    let day: String
    let amount: Double
}

struct SavingsData {
    var totalSavings: Double
    var breakdown: [ApplianceType: Double]
    var weeklyTrend: [DailySavings]
    var co2Avoided: Double
}
