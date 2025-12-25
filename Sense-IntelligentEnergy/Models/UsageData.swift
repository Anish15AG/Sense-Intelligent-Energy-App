//
//  UsageData.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import Foundation

struct UsageData: Identifiable {
    let id = UUID()
    let hour: Date
    let usage: Double //kW
    
    var timeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        return formatter.string(from: hour)
    }
}
