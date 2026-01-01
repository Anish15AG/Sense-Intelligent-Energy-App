//
//  AppliancesViewModel.swift
//  Sense-IntelligentEnergy
//
//  ViewModel for the Appliances tab
//  Manages appliance list, state, and scheduling
//


import Foundation
import SwiftUI
import Combine

class AppliancesViewModel: ObservableObject {
    @Published var appliances: [Appliance] = []
    
    init() {
        loadMockAppliances()
    }
    
    // MARK: - Actions
    
    func toggleAppliance(_ appliance: Appliance) {
        HapticManager.shared.impact(style: .medium)
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index].isOn.toggle()
            
            appliances[index].usageCount += 1
        }
    }
    
    func addMockAppliance() {
        // List of potential devices to "discover"
        let potentialDevices: [(name: String, type: ApplianceType)] = [
            ("Smart Lamp", .smartLights),
            ("Bedroom AC", .airConditioner),
            ("Kitchen Fridge", .refrigerator),
            ("Living TV", .smartTV)
        ]
        
        // Pick a random one
        let randomDevice = potentialDevices.randomElement()!
        
        let newAppliance = Appliance(
            name: randomDevice.name,
            type: randomDevice.type,
            isOn: false,
            details: .ac(temperature: 24, schedule: "Auto") // Default details
        )
        
        withAnimation {
            appliances.append(newAppliance)
        }
        HapticManager.shared.notification(type: .success)
    }
    
    // MARK: - Helper: Color Mapping
    // Returns a color based on the appliance type for that "Shortcuts" look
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
    
    // MARK: - Initial Data
    private func loadMockAppliances() {
        appliances = [
            Appliance(name: "Air Conditioner", type: .airConditioner, isOn: true, details: .ac(temperature: 24, schedule: "Mon–Fri")),
            Appliance(name: "Washing Machine", type: .washingMachine, isOn: false, details: .washingMachine(schedule: "Today, 11 PM")),
            Appliance(name: "Water Geyser", type: .waterGeyser, isOn: true, details: .geyser(timerMinutes: 30))
        ]
    }
}
