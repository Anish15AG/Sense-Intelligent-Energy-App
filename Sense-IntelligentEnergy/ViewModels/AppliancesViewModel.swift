//
//  AppliancesViewModel.swift
//  Sense-IntelligentEnergy
//
//  ViewModel for the Appliances tab
//  Manages appliance list, state, and scheduling
//

import Foundation
import Combine

class AppliancesViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var appliances: [Appliance] = []
    
    // MARK: - Initialization
    
    init() {
        loadMockAppliances()
    }
    
    // MARK: - Public Methods
    
    /// Toggles an appliance's on/off state with haptic feedback
    /// - Parameter appliance: The appliance to toggle
    func toggleAppliance(_ appliance: Appliance) {
        // Trigger haptic feedback
        HapticManager.shared.impact(style: .medium)
        
        // Find and toggle the appliance
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index].isOn.toggle()
        }
    }
    
    /// Updates the schedule for a specific appliance
    /// - Parameters:
    ///   - appliance: The appliance to update
    ///   - schedule: The new schedule string
    func updateSchedule(for appliance: Appliance, schedule: String) {
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            var updatedAppliance = appliances[index]
            
            // Update the schedule based on appliance type
            switch updatedAppliance.details {
            case .ac(let temperature, _):
                updatedAppliance.details = .ac(temperature: temperature, schedule: schedule)
            case .washingMachine(_):
                updatedAppliance.details = .washingMachine(schedule: schedule)
            case .geyser(let timerMinutes):
                // Geyser uses timer, not schedule, so we don't update it here
                // This is a placeholder for future enhancement
                updatedAppliance.details = .geyser(timerMinutes: timerMinutes)
            }
            
            appliances[index] = updatedAppliance
        }
    }
    
    // MARK: - Private Methods
    
    /// Loads mock appliances data
    private func loadMockAppliances() {
        appliances = [
            Appliance(
                name: "Air Conditioner",
                type: .airConditioner,
                isOn: true,
                details: .ac(temperature: 24, schedule: "Mon–Fri, 8–10 PM")
            ),
            Appliance(
                name: "Washing Machine",
                type: .washingMachine,
                isOn: false,
                details: .washingMachine(schedule: "Today, 11:00 PM")
            ),
            Appliance(
                name: "Water Geyser",
                type: .waterGeyser,
                isOn: true,
                details: .geyser(timerMinutes: 30)
            )
        ]
    }
}
