//
//  ProfileViewModel.swift
//  Sense-IntelligentEnergy
//
//  ViewModel for the Profile tab
//  Manages user preferences, tariff selection, and settings
//

import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var userName: String = "Alex"
    @Published var selectedTariff: String = "ToD"
    @Published var notifyForSavings: Bool = true
    @Published var autoSchedule: Bool = true
    
    // MARK: - Initialization
    
    init() {
        // Mock data is initialized directly in property declarations
    }
    
    // MARK: - Public Methods
    
    /// Updates the selected tariff plan
    /// - Parameter tariff: The new tariff plan identifier
    func updateTariff(_ tariff: String) {
        selectedTariff = tariff
    }
    
    /// Toggles the notifications preference
    func toggleNotifications() {
        notifyForSavings.toggle()
    }
    
    /// Toggles the auto-schedule preference
    func toggleAutoSchedule() {
        autoSchedule.toggle()
    }
    
    /// Shows help information about DTOE functionality
    /// Placeholder for future implementation
    func showHelp() {
        // TODO: Implement help screen navigation or modal presentation
        // This will be implemented when the help view is created
        print("Help requested - DTOE explanation")
    }
}
