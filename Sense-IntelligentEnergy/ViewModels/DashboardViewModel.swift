//
//  DashboardViewModel.swift
//  Sense-IntelligentEnergy
//
//  Updated: Fixed Mock Data (No Randomness) & Notification Logic
//

import Foundation
import Combine
import SwiftUI

class DashboardViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var totalSavings: Double = 0.0
    @Published var currentUsage: Double = 0.0
    @Published var isPeakTariff: Bool = false
    
    // UI State
    @Published var activeRecommendation: Recommendation?
    
    // MISSING PROPERTY WAS LIKELY HERE:
    @Published var pendingRecommendations: [Recommendation] = []
    
    @Published var showNotificationSheet: Bool = false
    @Published var hasUnreadNotifications: Bool = false
    
    // Graph Data
    @Published var usageData: [UsageData] = []
    
    // Dependencies
    private var appliancesViewModel: AppliancesViewModel?
    
    // Computed Properties
    var formattedUsage: String {
        return String(format: "%.1f kW", currentUsage)
    }
    
    var formattedSavings: String {
        return "₹\(Int(totalSavings))"
    }
    
    var quickAccessAppliances: [Appliance] {
        return appliancesViewModel?.appliances.prefix(4).map { $0 } ?? []
    }
    
    // Initialization
    init(appliancesViewModel: AppliancesViewModel? = nil) {
        self.appliancesViewModel = appliancesViewModel
        loadFixedMockData()
    }
    
    func setAppliancesViewModel(_ viewModel: AppliancesViewModel) {
        self.appliancesViewModel = viewModel
    }
    
    // MARK: - Actions
    
    func acceptRecommendation(_ recommendation: Recommendation) {
        HapticManager.shared.impact(style: .medium)
        applyApplianceChange(recommendation)
        
        // Remove from active view
        withAnimation {
            self.activeRecommendation = nil
        }
    }
    
    // Called when user taps "Later" on the Dashboard
    func remindLater(_ recommendation: Recommendation) {
        HapticManager.shared.impact(style: .light)
        withAnimation {
            // 1. Remove from Dashboard Card
            self.activeRecommendation = nil
            
            // 2. Add to Pending List (This is what the Sheet reads)
            if !pendingRecommendations.contains(where: { $0.id == recommendation.id }) {
                pendingRecommendations.append(recommendation)
            }
            
            // 3. Trigger Red Dot
            self.hasUnreadNotifications = true
        }
    }
    
    func openNotificationSheet() {
        showNotificationSheet = true
        hasUnreadNotifications = false
    }
    
    // Called when user accepts from the Sheet
    func acceptFromSheet(_ recommendation: Recommendation) {
        applyApplianceChange(recommendation)
        
        // Remove from list
        if let index = pendingRecommendations.firstIndex(of: recommendation) {
            pendingRecommendations.remove(at: index)
        }
    }
    
    // Helper to apply the logic
    private func applyApplianceChange(_ recommendation: Recommendation) {
        guard let appliancesViewModel = appliancesViewModel else { return }
        
        if let index = appliancesViewModel.appliances.firstIndex(where: { $0.name == recommendation.applianceName }) {
            var updatedAppliance = appliancesViewModel.appliances[index]
            
            // Apply schedule logic
            switch updatedAppliance.details {
            case .ac(let temp, _):
                updatedAppliance.details = .ac(temperature: temp, schedule: recommendation.suggestedTime)
            case .washingMachine(_):
                updatedAppliance.details = .washingMachine(schedule: recommendation.suggestedTime)
            case .geyser(let timer):
                updatedAppliance.details = .geyser(timerMinutes: timer)
            }
            appliancesViewModel.appliances[index] = updatedAppliance
        }
    }
    
    func toggleAppliance(_ appliance: Appliance) {
        HapticManager.shared.impact(style: .medium)
        if let index = appliancesViewModel?.appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliancesViewModel?.appliances[index].isOn.toggle()
        }
    }
    
    // MARK: - Data Loading
    
    private func loadFixedMockData() {
        self.currentUsage = 2.5
        self.totalSavings = 114.0
        self.isPeakTariff = true
        
        // Mock Recommendation
        self.activeRecommendation = Recommendation(
            applianceName: "Washing Machine",
            suggestedTime: "11:00 PM",
            savingsAmount: 22.0,
            reason: "Shift for off-peak rates"
        )
        
        // Fixed Hourly Data
        let fixedPattern: [Double] = [
            0.3, 0.3, 0.3, 0.3, 0.4, 0.6, // 12 AM - 5 AM
            1.8, 2.5, 2.2, 1.5, 1.2, 1.1, // 6 AM - 11 AM
            1.0, 1.1, 1.3, 1.4, 1.6, 2.2, // 12 PM - 5 PM
            2.8, 3.2, 3.1, 2.9, 1.5, 0.8  // 6 PM - 11 PM
        ]
        
        var newData: [UsageData] = []
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        
        for (hour, usage) in fixedPattern.enumerated() {
            if let date = calendar.date(byAdding: .hour, value: hour, to: startOfDay) {
                newData.append(UsageData(hour: date, usage: usage))
            }
        }
        self.usageData = newData
    }
}
