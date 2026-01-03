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
        didSet {
            saveDevices() // Auto-save whenever list changes
        }
    }
    
    private let kDevicesKey = "saved_appliances"
    
    init() {
        loadDevices()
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
        } else {
            self.appliances = [] // Start empty if no data
        }
    }
    
    // MARK: - Actions
    
    func toggleAppliance(_ appliance: Appliance) {
        HapticManager.shared.impact(style: .medium)
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index].isOn.toggle()
            appliances[index].usageCount += 1
            // Save handled by didSet
        }
    }
    
    func addDevice(type: ApplianceType, name: String, completion: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let newAppliance = Appliance(
                name: name,
                type: type,
                isOn: false,
                details: self.defaultDetails(for: type)
            )
            
            withAnimation {
                self.appliances.append(newAppliance)
            }
            HapticManager.shared.notification(type: .success)
            completion()
        }
    }
    
    func deleteAppliance(_ appliance: Appliance) {
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            withAnimation {
                appliances.remove(at: index)
            }
            HapticManager.shared.notification(type: .warning)
        }
    }
    
    // MARK: - Helpers
    
    func color(for type: ApplianceType) -> Color {
        switch type {
        case .airConditioner: return .cyan
        case .waterGeyser: return .orange
        case .washingMachine: return .blue
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .smartLights: return .yellow
        }
    }
    
    private func defaultDetails(for type: ApplianceType) -> ApplianceDetails {
        switch type {
        case .airConditioner: return .ac(temperature: 24, schedule: "Auto")
        case .washingMachine: return .washingMachine(schedule: "None")
        case .waterGeyser: return .geyser(timerMinutes: 20)
        case .smartLights: return .smartLights(brightness: 0.8)
        default: return .ac(temperature: 24, schedule: "None")
        }
    }
}
