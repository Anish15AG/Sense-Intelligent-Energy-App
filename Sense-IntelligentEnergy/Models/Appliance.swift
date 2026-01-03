//
//  Appliance.swift
//  Sense-IntelligentEnergy
//
//  Updated: Added brightness support for Smart Lights
//

import Foundation
import SwiftUI

enum ApplianceType: String, CaseIterable, Codable {
    case airConditioner = "AC"
    case washingMachine = "Washing Machine"
    case waterGeyser = "Geyser"
    case refrigerator = "Refrigerator"
    case smartTV = "Smart TV"
    case smartLights = "Lights"
    
    var icon: String {
        switch self {
        case .airConditioner: return "air.conditioner.horizontal.fill"
        case .washingMachine: return "washer.fill"
        case .waterGeyser: return "drop.fill"
        case .refrigerator: return "refrigerator.fill"
        case .smartTV: return "tv.fill"
        case .smartLights: return "lightbulb.fill"
        }
    }
}

enum ApplianceDetails {
    case ac(temperature: Int, schedule: String)
    case washingMachine(schedule: String)
    case geyser(timerMinutes: Int)
    case smartLights(brightness: Double)
}

struct Appliance: Identifiable {
    let id: UUID
    var name: String
    var type: ApplianceType
    var isOn: Bool
    var details: ApplianceDetails
    var usageCount: Int = 0
    
    init(id: UUID = UUID(), name: String, type: ApplianceType, isOn: Bool, details: ApplianceDetails, usageCount: Int = 0) {
        self.id = id
        self.name = name
        self.type = type
        self.isOn = isOn
        self.details = details
        self.usageCount = usageCount
    }
}
