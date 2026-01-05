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

// 2. Room Entity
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

// 3. Expanded Appliance Types
enum ApplianceType: String, CaseIterable, Codable {
    // Heavy Load
    case airConditioner = "AC"
    case washingMachine = "Washing Machine"
    case waterGeyser = "Geyser"
    case refrigerator = "Refrigerator"
    case evCharger = "EV Charger"       // NEW
    
    // Medium Load
    case smartTV = "Smart TV"
    case ceilingFan = "Fan"             // NEW
    case robotVacuum = "Robot Vacuum"   // NEW
    case desktop = "Desktop PC"         // NEW
    
    // Low/Phantom Load (HomeKit Accessories)
    case smartLights = "Lights"
    case smartLock = "Smart Lock"       // NEW
    case securityCamera = "Camera"      // NEW
    case wifiHub = "Hub/Bridge"         // NEW
    case thermostat = "Thermostat"      // NEW
    
    var icon: String {
        switch self {
        case .airConditioner: return "air.conditioner.horizontal.fill"
        case .washingMachine: return "washer.fill"
        case .waterGeyser: return "drop.fill"
        case .refrigerator: return "refrigerator.fill"
        case .evCharger: return "bolt.car.fill"
        case .smartTV: return "tv.fill"
        case .ceilingFan: return "fanblades.fill"
        case .robotVacuum: return "bubbles.and.sparkles.fill"
        case .desktop: return "desktopcomputer"
        case .smartLights: return "lightbulb.fill"
        case .smartLock: return "lock.fill"
        case .securityCamera: return "video.fill"
        case .wifiHub: return "wifi.router.fill"
        case .thermostat: return "thermometer"
        }
    }
    
    // Average Power (kW)
    var typicalPower: Double {
        switch self {
        case .airConditioner: return 1.50
        case .waterGeyser: return 2.00
        case .washingMachine: return 0.50
        case .evCharger: return 7.20        // High Load
        case .refrigerator: return 0.15
        case .desktop: return 0.20
        case .ceilingFan: return 0.07       // 70W
        case .smartTV: return 0.10
        case .robotVacuum: return 0.05      // Charging
        case .smartLights: return 0.01
        case .wifiHub: return 0.01
        case .securityCamera: return 0.005  // 5W
        case .smartLock: return 0.002       // Negligible
        case .thermostat: return 0.005
        }
    }
}

// 4. Expanded Details (Codable)
enum ApplianceDetails: Codable {
    case ac(temperature: Int, schedule: String)
    case washingMachine(schedule: String)
    case geyser(timerMinutes: Int)
    case smartLights(brightness: Double)
    case fan(speed: Int)                    // NEW: Speed 1-5
    case thermostat(targetTemp: Int)        // NEW
    case battery(level: Int, status: String)// NEW: For Vacuums/Locks
    case simple(status: String)             // NEW: For Hubs/Cameras (Online/Offline)
    
    enum Keys: String, CodingKey {
        case type
        case temperature, schedule, timerMinutes, brightness, speed, targetTemp, level, status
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
        case .fan(let speed):
            try container.encode("fan", forKey: .type)
            try container.encode(speed, forKey: .speed)
        case .thermostat(let target):
            try container.encode("thermostat", forKey: .type)
            try container.encode(target, forKey: .targetTemp)
        case .battery(let level, let status):
            try container.encode("battery", forKey: .type)
            try container.encode(level, forKey: .level)
            try container.encode(status, forKey: .status)
        case .simple(let status):
            try container.encode("simple", forKey: .type)
            try container.encode(status, forKey: .status)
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
        case "fan":
            let speed = try container.decode(Int.self, forKey: .speed)
            self = .fan(speed: speed)
        case "thermostat":
            let target = try container.decode(Int.self, forKey: .targetTemp)
            self = .thermostat(targetTemp: target)
        case "battery":
            let level = try container.decode(Int.self, forKey: .level)
            let status = try container.decode(String.self, forKey: .status)
            self = .battery(level: level, status: status)
        case "simple":
            let status = try container.decode(String.self, forKey: .status)
            self = .simple(status: status)
        default:
            self = .ac(temperature: 24, schedule: "Auto")
        }
    }
}

// 5. Appliance Entity (Unchanged)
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
