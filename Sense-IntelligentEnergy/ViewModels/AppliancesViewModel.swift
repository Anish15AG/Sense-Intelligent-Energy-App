//
//  AppliancesViewModel.swift
//  Sense-IntelligentEnergy
//
//  Updated: Default details for Smart Lights
//

import Foundation
import SwiftUI
import Combine

class AppliancesViewModel: ObservableObject {
    @Published var appliances: [Appliance] = [] {
        didSet { saveDevices() }
    }
    @Published var rooms: [Room] = [] {
        didSet { saveRooms() }
    }
    
    private let kDevicesKey = "saved_appliances"
    private let kRoomsKey = "saved_rooms"
    
    init() {
        loadRooms()
        loadDevices()
    }
    
    // MARK: - Smart Helpers
    
    func suggestCategory(for roomName: String) -> RoomCategory {
        let lower = roomName.lowercased()
        if lower.contains("bed") || lower.contains("sleep") { return .bedroom }
        if lower.contains("kitchen") || lower.contains("cook") || lower.contains("dining") { return .kitchen }
        if lower.contains("bath") || lower.contains("wash") { return .bathroom }
        if lower.contains("work") || lower.contains("office") || lower.contains("study") { return .office }
        if lower.contains("garden") || lower.contains("patio") || lower.contains("garage") { return .outdoor }
        if lower.contains("living") || lower.contains("hall") || lower.contains("tv") { return .livingRoom }
        return .other
    }
    
    func getRoomName(for id: UUID) -> String {
        return rooms.first(where: { $0.id == id })?.name ?? "Unknown Room"
    }
    
    // MARK: - Actions (CRUD)
    
    func addRoom(name: String, category: RoomCategory) -> Room {
        let newRoom = Room(name: name, category: category)
        withAnimation { rooms.append(newRoom) }
        return newRoom
    }
    
    func addDevice(type: ApplianceType, name: String, roomId: UUID, completion: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let newAppliance = Appliance(
                name: name,
                type: type,
                roomId: roomId,
                isOn: false,
                details: self.defaultDetails(for: type)
            )
            withAnimation { self.appliances.append(newAppliance) }
            HapticManager.shared.notification(type: .success)
            completion()
        }
    }
    
    func toggleAppliance(_ appliance: Appliance) {
        HapticManager.shared.impact(style: .medium)
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index].isOn.toggle()
            appliances[index].usageCount += 1
        }
    }
    
    func deleteAppliance(_ appliance: Appliance) {
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            withAnimation { appliances.remove(at: index) }
            HapticManager.shared.notification(type: .warning)
        }
    }
    
    func deleteRoom(_ room: Room) {
        withAnimation {
            appliances.removeAll { $0.roomId == room.id }
            rooms.removeAll { $0.id == room.id }
        }
        HapticManager.shared.notification(type: .warning)
    }
    
    // MARK: - Persistence
    
    private func saveDevices() {
        if let encoded = try? JSONEncoder().encode(appliances) {
            UserDefaults.standard.set(encoded, forKey: kDevicesKey)
        }
    }
    
    private func loadDevices() {
        if let data = UserDefaults.standard.data(forKey: kDevicesKey),
           let decoded = try? JSONDecoder().decode([Appliance].self, from: data) {
            self.appliances = decoded
        }
    }
    
    private func saveRooms() {
        if let encoded = try? JSONEncoder().encode(rooms) {
            UserDefaults.standard.set(encoded, forKey: kRoomsKey)
        }
    }
    
    private func loadRooms() {
        if let data = UserDefaults.standard.data(forKey: kRoomsKey),
           let decoded = try? JSONDecoder().decode([Room].self, from: data) {
            self.rooms = decoded
        }
    }
    
    // MARK: - Appearance & Defaults
    
    func color(for type: ApplianceType) -> Color {
        switch type {
        // High Power (Warm Colors)
        case .airConditioner: return .cyan
        case .waterGeyser: return .orange
        case .evCharger: return .green
            
        // Medium Power (Cool Colors)
        case .washingMachine: return .blue
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .desktop: return .blue
            
        // Low Power / Accessories (Neutral/Soft Colors)
        case .ceilingFan: return .teal
        case .smartLights: return .yellow
        case .smartLock: return .gray
        case .securityCamera: return .red
        case .wifiHub: return .secondary
        case .robotVacuum: return .mint
        case .thermostat: return .orange
        }
    }
    
    private func defaultDetails(for type: ApplianceType) -> ApplianceDetails {
        switch type {
        case .airConditioner: return .ac(temperature: 24, schedule: "Auto")
        case .washingMachine: return .washingMachine(schedule: "None")
        case .waterGeyser: return .geyser(timerMinutes: 20)
        case .smartLights: return .smartLights(brightness: 0.8)
        
        // New Defaults
        case .ceilingFan: return .fan(speed: 3)
        case .thermostat: return .thermostat(targetTemp: 22)
        case .robotVacuum: return .battery(level: 100, status: "Docked")
        case .smartLock: return .battery(level: 90, status: "Locked")
        case .evCharger: return .simple(status: "Ready")
        case .securityCamera, .wifiHub, .desktop, .smartTV, .refrigerator:
            return .simple(status: "Active")
        }
    }
}
