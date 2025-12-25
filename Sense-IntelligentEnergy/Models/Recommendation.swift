//
//  Recommendation.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import Foundation

struct Recommendation: Identifiable, Equatable {
    let id: UUID
    let applianceName: String
    let suggestedTime: String
    let savingsAmount: Double
    let reason: String
    
    init(id: UUID = UUID(), applianceName: String, suggestedTime: String, savingsAmount: Double, reason: String) {
        self.id = id
        self.applianceName = applianceName
        self.suggestedTime = suggestedTime
        self.savingsAmount = savingsAmount
        self.reason = reason
    }
}
