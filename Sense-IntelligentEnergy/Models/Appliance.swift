//
//  Appliance.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import Foundation

enum ApplianceType: String, CaseIterable {
    case airConditioner = "AC"
    case washingMachine = "WM"
    case waterGeyser = "Geyser"
    
    var icon: String {
        switch self {
        case .airConditioner: return "air.conditioner.horizontal"
        case .washingMachine: return "washer"
        case .waterGeyser: return "drop.fill"
        }
    }
}

enum ApplianceDetails {
    case ac(temperature: Int, schedule: String)
    case washingMachine(schedule: String)
    case geyser(timerMinutes: Int)
}

struct Appliance: Identifiable {
    let id: UUID
    var name: String
    var type: ApplianceType
    var isOn: Bool
    var details: ApplianceDetails
    
    init(id: UUID = UUID(), name: String, type: ApplianceType, isOn: Bool, details: ApplianceDetails) {
        self.id = id
        self.name = name
        self.type = type
        self.isOn = isOn
        self.details = details
    }
}
