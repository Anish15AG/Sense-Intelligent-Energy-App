//
//  AppliancesViewModel.swift
//  Sense-IntelligentEnergy
//
//  ViewModel for managing appliances
//  This is a minimal implementation to support DashboardViewModel
//  Full implementation will be completed in task 4
//

import Foundation
import Combine

class AppliancesViewModel: ObservableObject {
    @Published var appliances: [Appliance] = []
    
    init() {
        loadMockAppliances()
    }
    
    // MARK: - Private Methods
    
    /// Loads mock appliances (temporary implementation)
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
