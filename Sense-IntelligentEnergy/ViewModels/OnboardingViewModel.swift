//
//  OnboardingViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import Foundation
import SwiftUI

class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    @Published var userName: String = ""
    @Published var selectedTariff: String = "Peak/Off-Peak"
    
    // Simulates a loading state when finishing setup
    @Published var isSettingUp: Bool = false
    
    // User Defaults Keys
    private let kUserName = "user_name"
    private let kTariff = "user_tariff"
    private let kHasOnboarded = "hasCompletedOnboarding"
    
    func completeOnboarding() {
        withAnimation {
            isSettingUp = true
        }
        
        // Simulate "Creating Account" delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Save Data
            UserDefaults.standard.set(self.userName, forKey: self.kUserName)
            UserDefaults.standard.set(self.selectedTariff, forKey: self.kTariff)
            
            // Mark Onboarding as Complete 
            UserDefaults.standard.set(true, forKey: self.kHasOnboarded)
            
            self.isSettingUp = false
        }
    }
    
    func nextPage() {
        withAnimation {
            currentPage += 1
        }
    }
}
