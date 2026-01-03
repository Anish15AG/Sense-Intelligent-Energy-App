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
    // MARK: User Info
    @Published var userName: String = ""
    @Published var userEmail: String = "user@sense.app" // Placeholder until Auth is real
    @Published var memberSince: String = "Member since 2025"
    
    // MARK: Preferences
    @Published var selectedTariff: String = "Peak/Off-Peak"
    @Published var monthlyBudget: String = ""
    @Published var notifyForSavings: Bool = true
    @Published var autoSchedule: Bool = true
    @Published var hasSolar: Bool = false
    
    // MARK: App Info
    let appVersion: String = "1.0.2"
    
    // Keys
    private let kUserName = "user_name"
    private let kTariff = "user_tariff"
    private let kBudget = "user_budget"
    private let kHasSolar = "user_has_solar"
    
    // MARK: Initialization
    init() {
        loadUserProfile()
    }
    
    func loadUserProfile() {
        // Load data saved during Onboarding
        self.userName = UserDefaults.standard.string(forKey: kUserName) ?? "Sense User"
        self.selectedTariff = UserDefaults.standard.string(forKey: kTariff) ?? "Peak/Off-Peak"
        self.monthlyBudget = UserDefaults.standard.string(forKey: kBudget) ?? "3000"
        self.hasSolar = UserDefaults.standard.bool(forKey: kHasSolar)
    }
    
    // MARK: Actions
    func updateTariff(_ tariff: String) {
        selectedTariff = tariff
        saveProfile()
    }
    
    func signOut() {
        // For now, we just clear the onboarding flag to test the flow again
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        // In real app: Supabase.auth.signOut()
    }
    
    private func saveProfile() {
        UserDefaults.standard.set(selectedTariff, forKey: kTariff)
        // Add other saves if needed
    }
}
