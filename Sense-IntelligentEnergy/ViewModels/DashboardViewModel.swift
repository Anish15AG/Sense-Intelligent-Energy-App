//
//  DashboardViewModel.swift
//  Sense-IntelligentEnergy
//
//  ViewModel for the Dashboard/Home tab
//  Manages savings, usage, recommendations, and quick access appliances
//

import Foundation
import Combine

class DashboardViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var totalSavings: Double = 0.0
    @Published var currentUsage: Double = 0.0
    @Published var isPeakTariff: Bool = false
    @Published var recommendation: Recommendation?
    @Published var usageData: [UsageData] = []
    
    // MARK: - Dependencies
    
    /// Reference to AppliancesViewModel for shared appliance state
    private var appliancesViewModel: AppliancesViewModel?
    
    // MARK: - Computed Properties
    
    /// Quick access to appliances from the shared AppliancesViewModel
    var quickAccessAppliances: [Appliance] {
        return appliancesViewModel?.appliances ?? []
    }
    
    /// Formatted usage string with one decimal precision
    var formattedUsage: String {
        return String(format: "%.1f kW", currentUsage)
    }
    
    /// Formatted savings string
    var formattedSavings: String {
        return "₹\(Int(totalSavings))"
    }
    
    // MARK: - Initialization
    
    init(appliancesViewModel: AppliancesViewModel? = nil) {
        self.appliancesViewModel = appliancesViewModel
        loadMockData()
    }
    
    /// Sets the appliances view model for state synchronization
    /// - Parameter viewModel: The AppliancesViewModel to sync with
    func setAppliancesViewModel(_ viewModel: AppliancesViewModel) {
        self.appliancesViewModel = viewModel
    }
    
    // MARK: - Public Methods
    
    /// Accepts a recommendation, updates appliance schedule, and dismisses the card
    /// - Parameter recommendation: The recommendation to accept
    func acceptRecommendation(_ recommendation: Recommendation) {
        // Trigger haptic feedback
        HapticManager.shared.impact(style: .medium)
        
        // Update the appliance schedule in the shared AppliancesViewModel
        guard let appliancesViewModel = appliancesViewModel else {
            self.recommendation = nil
            return
        }
        
        if let index = appliancesViewModel.appliances.firstIndex(where: { $0.name == recommendation.applianceName }) {
            var updatedAppliance = appliancesViewModel.appliances[index]
            
            // Update the schedule based on appliance type
            switch updatedAppliance.details {
            case .ac(let temperature, _):
                updatedAppliance.details = .ac(temperature: temperature, schedule: recommendation.suggestedTime)
            case .washingMachine(_):
                updatedAppliance.details = .washingMachine(schedule: recommendation.suggestedTime)
            case .geyser(let timerMinutes):
                updatedAppliance.details = .geyser(timerMinutes: timerMinutes)
            }
            
            appliancesViewModel.appliances[index] = updatedAppliance
        }
        
        // Dismiss the recommendation card
        self.recommendation = nil
    }
    
    /// Dismisses the recommendation without making changes
    /// - Parameter recommendation: The recommendation to dismiss
    func remindLater(_ recommendation: Recommendation) {
        // Simply dismiss the card without any changes
        self.recommendation = nil
    }
    
    /// Toggles an appliance's on/off state with haptic feedback
    /// - Parameter appliance: The appliance to toggle
    func toggleAppliance(_ appliance: Appliance) {
        // Trigger haptic feedback
        HapticManager.shared.impact(style: .medium)
        
        // Toggle the appliance in the shared AppliancesViewModel
        guard let appliancesViewModel = appliancesViewModel else { return }
        
        if let index = appliancesViewModel.appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliancesViewModel.appliances[index].isOn.toggle()
        }
    }
    
    // MARK: - Private Methods
    
    /// Loads mock data for the dashboard
    private func loadMockData() {
        // Set mock values
        totalSavings = 114.0
        currentUsage = 2.8
        isPeakTariff = true
        
        // Create mock recommendation
        recommendation = Recommendation(
            applianceName: "Washing Machine",
            suggestedTime: "11:00 PM",
            savingsAmount: 22.0,
            reason: "Off-peak tariff"
        )
        
        // Create mock usage data for chart
        usageData = [
            UsageData(timeLabel: "Morning", usage: 0.8, budget: 1.0),
            UsageData(timeLabel: "Afternoon", usage: 1.2, budget: 1.0),
            UsageData(timeLabel: "Evening", usage: 2.8, budget: 1.0)
        ]
        
        // Note: quickAccessAppliances are now sourced from AppliancesViewModel
        // and accessed via the computed property
    }
}
