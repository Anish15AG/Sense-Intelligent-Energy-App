//
//  Appliance.swift
//  Sense-IntelligentEnergy
//
//  Updated: Added brightness support for Smart Lights
//

import Foundation
import SwiftUI

enum RoomCategory: String, CaseIterable, Codable {
    case livingRoom = "Living Room"
    case bedroom = "Bedroom"
    case kitchen = "Kitchen"
    case bathroom = "Bathroom"
    case office = "Office"
    case outdoor = "Outdoor"
    case dining = "Dining"
    case other = "General"
    
    var icon: String {
        switch self {
        case .livingRoom: return "sofa.fill"
        case .bedroom: return "bed.double.fill"
        case .kitchen: return "cooktop.fill"
        case .bathroom: return "bathtub.fill"
        case .office: return "desktopcomputer"
        case .outdoor: return "tree.fill"
        case .dining: return "table.furniture.fill"
        case .other: return "house.fill"
        }
    }
}

// Room Object
struct Room: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var category: RoomCategory
    
    init(id: UUID = UUID(), name: String, category: RoomCategory) {
        self.id = id
        self.name = name
        self.category = category
    }
}

// Appliance Types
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
    
    var typicalPower: Double {
        switch self {
        case .airConditioner: return 1.50
        case .waterGeyser: return 2.00
        case .washingMachine: return 0.50
        case .refrigerator: return 0.15
        case .smartTV: return 0.10
        case .smartLights: return 0.01
        }
    }
}

// 4. Appliance Details
enum ApplianceDetails: Codable {
    case ac(temperature: Int, schedule: String)
    case washingMachine(schedule: String)
    case geyser(timerMinutes: Int)
    case smartLights(brightness: Double)
    
    enum Keys: String, CodingKey {
        case type
        case temperature, schedule, timerMinutes, brightness
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Keys.self)
        switch self {
        case .ac(let temp, let schedule):
            try container.encode("ac", forKey: .type)
            try container.encode(temp, forKey: .temperature)
            try container.encode(schedule, forKey: .schedule)
        case .washingMachine(let schedule):
            try container.encode("washingMachine", forKey: .type)
            try container.encode(schedule, forKey: .schedule)
        case .geyser(let timer):
            try container.encode("geyser", forKey: .type)
            try container.encode(timer, forKey: .timerMinutes)
        case .smartLights(let brightness):
            try container.encode("smartLights", forKey: .type)
            try container.encode(brightness, forKey: .brightness)
        }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        let type = try container.decode(String.self, forKey: .type)
        
        switch type {
        case "ac":
            let temp = try container.decode(Int.self, forKey: .temperature)
            let schedule = try container.decode(String.self, forKey: .schedule)
            self = .ac(temperature: temp, schedule: schedule)
        case "washingMachine":
            let schedule = try container.decode(String.self, forKey: .schedule)
            self = .washingMachine(schedule: schedule)
        case "geyser":
            let timer = try container.decode(Int.self, forKey: .timerMinutes)
            self = .geyser(timerMinutes: timer)
        case "smartLights":
            let brightness = try container.decode(Double.self, forKey: .brightness)
            self = .smartLights(brightness: brightness)
        default:
            self = .ac(temperature: 24, schedule: "Auto")
        }
    }
}

struct Appliance: Identifiable, Codable {
    let id: UUID
    var name: String
    var type: ApplianceType
    var roomId: UUID
    var isOn: Bool
    var details: ApplianceDetails
    var usageCount: Int = 0
    
    init(id: UUID = UUID(), name: String, type: ApplianceType, roomId: UUID, isOn: Bool, details: ApplianceDetails, usageCount: Int = 0) {
        self.id = id
        self.name = name
        self.type = type
        self.roomId = roomId
        self.isOn = isOn
        self.details = details
        self.usageCount = usageCount
    }
}
