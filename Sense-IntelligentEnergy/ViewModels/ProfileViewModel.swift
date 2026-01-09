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
    @Published var userName: String = ""
    @Published var userEmail: String = "user@sense.app"
    @Published var memberSince: String = "Member since 2025"
    
    // Preferences
    @Published var selectedTariff: String = "ToD"
    @Published var monthlyBudget: String = ""
    @Published var notifyForSavings: Bool = true
    @Published var autoSchedule: Bool = true
    @Published var hasSolar: Bool = false
    
    let appVersion: String = "1.0.2"
    
    private let kUserName = "user_name"
    private let kTariff = "user_tariff"
    private let kBudget = "user_budget"
    private let kHasSolar = "user_has_solar"
    
    init() {
        loadUserProfile()
    }
    
    func loadUserProfile() {
        self.userName = UserDefaults.standard.string(forKey: kUserName) ?? "Sense User"
        self.monthlyBudget = UserDefaults.standard.string(forKey: kBudget) ?? "3000"
        self.hasSolar = UserDefaults.standard.bool(forKey: kHasSolar)
        
        // FIX: Normalize Tariff String
        let savedTariff = UserDefaults.standard.string(forKey: kTariff) ?? "Peak/Off-Peak"
        if savedTariff == "Fixed Rate" {
            self.selectedTariff = "Fixed"
        } else {
            self.selectedTariff = "ToD" // Map "Peak/Off-Peak" to "ToD"
        }
    }
    
    func updateTariff(_ tariff: String) {
        selectedTariff = tariff
        let saveValue = (tariff == "Fixed") ? "Fixed Rate" : "Peak/Off-Peak"
        UserDefaults.standard.set(saveValue, forKey: kTariff)
    }
    
    func signOut() {
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
    }
}
