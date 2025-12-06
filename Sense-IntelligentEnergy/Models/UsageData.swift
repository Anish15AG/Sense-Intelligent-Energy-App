//
//  UsageData.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import Foundation

struct UsageData: Identifiable {
    let id = UUID()
    let timeLabel: String
    let usage: Double
    let budget: Double
}
