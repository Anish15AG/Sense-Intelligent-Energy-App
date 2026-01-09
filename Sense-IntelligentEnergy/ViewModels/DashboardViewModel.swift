//
//  DashboardViewModel.swift
//  Sense-IntelligentEnergy
//
//  Updated: Fixed "Switch must be exhaustive" error
//

import Foundation
import Combine
import SwiftUI

class DashboardViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var totalSavings: Double = 0.0
    @Published var currentUsage: Double = 0.0
    @Published var isPeakTariff: Bool = false
    
    // User Goals & Routine
    @Published var userBudget: Double = 3000.0
    @Published var hasSolar: Bool = false
    @Published var userRoutine: String = "Mostly Evenings" // Default
    
    // UI State
    @Published var activeRecommendation: Recommendation?
    @Published var pendingRecommendations: [Recommendation] = []
    @Published var showNotificationSheet: Bool = false
    @Published var hasUnreadNotifications: Bool = false
    @Published var usageData: [UsageData] = []
    
    private var appliancesViewModel: AppliancesViewModel?
    private var cancellables = Set<AnyCancellable>()
    
    // Formatted Strings
    var formattedUsage: String {
        return String(format: "%.2f kW", currentUsage)
    }
    
    var formattedSavings: String {
        return "₹\(Int(totalSavings))"
    }
    
    var quickAccessAppliances: [Appliance] {
        guard let appVM = appliancesViewModel else { return [] }
        return appVM.appliances
            .sorted(by: { $0.usageCount > $1.usageCount })
            .prefix(3)
            .map { $0 }
    }
    
    // MARK: - Initialization
    init(appliancesViewModel: AppliancesViewModel? = nil) {
        self.appliancesViewModel = appliancesViewModel
        
        loadUserGoals()         // 1. Read Settings
        generateSimulatedGraph() // 2. Draw Graph based on Settings
        
        // 3. Set Base Load (Phantom Power) initially
        self.currentUsage = 0.20
        
        if let vm = appliancesViewModel {
            setAppliancesViewModel(vm)
        }
    }
    
    func loadUserGoals() {
        // Read from Onboarding defaults
        let budgetString = UserDefaults.standard.string(forKey: "user_budget") ?? "3000"
        self.userBudget = Double(budgetString) ?? 3000.0
        self.hasSolar = UserDefaults.standard.bool(forKey: "user_has_solar")
        self.userRoutine = UserDefaults.standard.string(forKey: "user_routine") ?? "Mostly Evenings"
        
        // Reload graph if goals change
        generateSimulatedGraph()
    }
    
    func setAppliancesViewModel(_ viewModel: AppliancesViewModel) {
        self.appliancesViewModel = viewModel
        
        // Listen to changes in the Appliance List
        viewModel.$appliances
            .sink { [weak self] appliances in
                self?.objectWillChange.send()
                self?.recalculateUsage(appliances: appliances)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Logic 1 Current Usage
    private func recalculateUsage(appliances: [Appliance]) {
        let baseLoad = 0.20 // Phantom Power
        
        let activeLoad = appliances
            .filter { $0.isOn }
            .reduce(0.0) { result, appliance in
                return result + appliance.type.typicalPower
            }
        
        self.currentUsage = baseLoad + activeLoad
    }
    
    // MARK: - Logic 2: Simulation (The Graph)
    private func generateSimulatedGraph() {
        var newData: [UsageData] = []
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        
        // Define Patterns based on User Routine
        let pattern: [Double]
        
        if userRoutine == "Spread Throughout Day" {
            // WFH / Stay at Home: Higher mid-day usage
            pattern = [
                0.3, 0.3, 0.3, 0.3, 0.4, 0.6, // Night (12-5)
                1.2, 1.8, 2.0, 2.2, 2.1, 2.0, // Morning (6-11)
                2.2, 2.4, 2.5, 2.3, 2.2, 2.5, // Afternoon (12-5) - HIGH
                2.8, 3.0, 2.8, 2.0, 1.5, 0.8  // Evening (6-11)
            ]
        } else {
            // Mostly Evenings (Office/School): Low day, High evening
            pattern = [
                0.2, 0.2, 0.2, 0.2, 0.3, 0.5, // Night (12-5)
                1.5, 2.0, 1.0, 0.5, 0.4, 0.4, // Morning Peak (6-11) - Get ready
                0.4, 0.4, 0.5, 0.6, 1.5, 2.5, // Afternoon (12-5) - LOW
                3.2, 3.5, 3.0, 2.5, 1.5, 0.8  // Evening Peak (6-11) - HIGH
            ]
        }
        
        // Generate Data Points
        for (hour, baseUsage) in pattern.enumerated() {
            if let date = calendar.date(byAdding: .hour, value: hour, to: startOfDay) {
                // Add a little random noise so it looks "organic"
                let noise = Double.random(in: -0.1...0.1)
                let finalUsage = max(0.2, baseUsage + noise)
                newData.append(UsageData(hour: date, usage: finalUsage))
            }
        }
        
        // Update Graph
        self.usageData = newData
        
        // Set Mock Savings based on curve
        self.totalSavings = self.usageData.reduce(0) { $0 + ($1.usage * 0.5) }
    }
    
    // MARK: - Actions
    func acceptRecommendation(_ recommendation: Recommendation) {
        HapticManager.shared.impact(style: .medium)
        applyApplianceChange(recommendation)
        withAnimation { self.activeRecommendation = nil }
    }
    
    func remindLater(_ recommendation: Recommendation) {
        HapticManager.shared.impact(style: .light)
        withAnimation {
            self.activeRecommendation = nil
            if !pendingRecommendations.contains(where: { $0.id == recommendation.id }) {
                pendingRecommendations.append(recommendation)
            }
            self.hasUnreadNotifications = true
        }
    }
    
    func openNotificationSheet() {
        showNotificationSheet = true
        hasUnreadNotifications = false
    }
    
    func acceptFromSheet(_ recommendation: Recommendation) {
        applyApplianceChange(recommendation)
        if let index = pendingRecommendations.firstIndex(of: recommendation) {
            pendingRecommendations.remove(at: index)
        }
    }
    
    private func applyApplianceChange(_ recommendation: Recommendation) {
        guard let appliancesViewModel = appliancesViewModel else { return }
        if let index = appliancesViewModel.appliances.firstIndex(where: { $0.name == recommendation.applianceName }) {
            var updatedAppliance = appliancesViewModel.appliances[index]
            switch updatedAppliance.details {
            case .ac(let temp, _):
                updatedAppliance.details = .ac(temperature: temp, schedule: recommendation.suggestedTime)
            case .washingMachine(_):
                updatedAppliance.details = .washingMachine(schedule: recommendation.suggestedTime)
            case .geyser(let timer):
                updatedAppliance.details = .geyser(timerMinutes: timer)
            default: break
            }
            appliancesViewModel.appliances[index] = updatedAppliance
        }
    }
    
    func toggleAppliance(_ appliance: Appliance) {
        appliancesViewModel?.toggleAppliance(appliance)
    }
}
