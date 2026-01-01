//
//  AppliancesViewModel.swift
//  Sense-IntelligentEnergy
//
//  Updated: Empty by default, supports manual adding with simulation
//

import Foundation
import SwiftUI
import Combine

class AppliancesViewModel: ObservableObject {
    @Published var appliances: [Appliance] = []
    
    init() {
        // Start empty for the "New User" experience
        // loadMockAppliances() <--- Removed
    }
    
    // MARK: - Actions
    
    func toggleAppliance(_ appliance: Appliance) {
        HapticManager.shared.impact(style: .medium)
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index].isOn.toggle()
            // Increment usage for Dashboard Quick Access logic
            appliances[index].usageCount += 1
        }
    }
    
    /// Adds a specific device (called from the Sheet)
    func addDevice(type: ApplianceType, name: String, completion: @escaping () -> Void) {
        // Simulate a "Connecting..." network delay (1.5 seconds)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let newAppliance = Appliance(
                name: name,
                type: type,
                isOn: false,
                // Assign default details based on type (Logic placeholder)
                details: self.defaultDetails(for: type)
            )
            
            withAnimation {
                self.appliances.append(newAppliance)
            }
            HapticManager.shared.notification(type: .success)
            completion()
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
        // Fallback for types not yet in ApplianceDetails enum
        default: return .ac(temperature: 24, schedule: "None")
        }
    }
}
