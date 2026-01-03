//
//  OnboardingViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import Foundation
import SwiftUI

enum OnboardingFlowState {
    case tour       // Screens 1-3
    case auth       // Screen 4 (Login/Signup)
    case setup      // Screen 5 (Tariff/Budget)
    case completed  // Done
}

class OnboardingViewModel: ObservableObject {
    // Navigation State
    @Published var currentPage: Int = 0
    @Published var flowState: OnboardingFlowState = .tour
    
    // Auth State
    @Published var isLoginMode: Bool = false // Toggle between Sign Up / Login
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var userName: String = ""
    
    // Setup Data (The "Relevant Details")
    @Published var selectedTariff: String = "Peak/Off-Peak"
    @Published var householdSize: Int = 2
    @Published var monthlyBudget: String = ""
    
    // Loading State
    @Published var isProcessing: Bool = false
    
    // User Defaults Keys
    private let kUserName = "user_name"
    private let kTariff = "user_tariff"
    private let kBudget = "user_budget"
    private let kHasOnboarded = "hasCompletedOnboarding"
    
    // MARK: - Actions
    
    func handleAuth() {
        hideKeyboard()
        withAnimation { isProcessing = true }
        
        // SIMULATION: Supabase Auth Call would go here
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isProcessing = false
            
            if self.isLoginMode {
                // If Login, skip setup and finish
                self.completeOnboarding()
            } else {
                // If Sign Up, go to Setup Screen
                withAnimation {
                    self.flowState = .setup
                    self.currentPage = 4 // Move to Setup Page
                }
            }
        }
    }
    
    // FIX: Added this missing function
    func completeOnboarding() {
        withAnimation { isProcessing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.saveLocally()
            self.isProcessing = false
            self.flowState = .completed
        }
    }
    
    func completeSetup() {
        hideKeyboard()
        withAnimation { isProcessing = true }
        
        // SIMULATION: Supabase Database Insert (Profiles Table)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.saveLocally()
            self.isProcessing = false
            self.flowState = .completed
        }
    }
    
    private func saveLocally() {
        // Only save name if we have it (might be empty on login)
        if !self.userName.isEmpty {
            UserDefaults.standard.set(self.userName, forKey: self.kUserName)
        }
        UserDefaults.standard.set(self.selectedTariff, forKey: self.kTariff)
        UserDefaults.standard.set(self.monthlyBudget, forKey: self.kBudget)
        
        // Mark Onboarding as Complete (Triggers switch to Main App)
        UserDefaults.standard.set(true, forKey: self.kHasOnboarded)
    }
    
    // MARK: - Helpers
    
    func nextPage() {
        withAnimation {
            if currentPage < 2 {
                currentPage += 1
            } else if currentPage == 2 {
                currentPage += 1
                flowState = .auth
            }
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
