//
//  OnboardingViewModel.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import Foundation
import SwiftUI

enum OnboardingFlowState {
    case tour, auth, setup, completed
}

class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    @Published var flowState: OnboardingFlowState = .tour
    
    @Published var isLoginMode: Bool = false
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var userName: String = ""
    
    // Updated Personalization Data
    @Published var hasSolar: Bool = false
    @Published var dailyRoutine: String = "Mostly Evenings"
    @Published var monthlyBudget: String = ""
    
    @Published var isProcessing: Bool = false
    @Published var loadingMessage: String = "Processing..."
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    private let kUserName = "user_name"
    private let kHasSolar = "user_has_solar"
    private let kRoutine = "user_routine"
    private let kBudget = "user_budget"
    private let kHasOnboarded = "hasCompletedOnboarding"
    private let kIsRegistered = "is_registered"
    
    init() {
        checkResumeState()
    }
    
    private func checkResumeState() {
        if UserDefaults.standard.bool(forKey: kIsRegistered) && !UserDefaults.standard.bool(forKey: kHasOnboarded) {
            self.flowState = .setup
            self.currentPage = 4
            self.userName = UserDefaults.standard.string(forKey: kUserName) ?? ""
        }
    }
    
    func handleAuth() {
        if email.trimmingCharacters(in: .whitespaces).isEmpty || password.isEmpty {
            alertMessage = "Please enter your email and password."
            showAlert = true
            return
        }
        if !isLoginMode && userName.trimmingCharacters(in: .whitespaces).isEmpty {
            alertMessage = "Please enter your name."
            showAlert = true
            return
        }
        
        hideKeyboard()
        loadingMessage = isLoginMode ? "Logging in..." : "Creating account..."
        withAnimation { isProcessing = true }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isProcessing = false
            if self.isLoginMode {
                self.completeOnboarding()
            } else {
                UserDefaults.standard.set(true, forKey: self.kIsRegistered)
                if !self.userName.isEmpty { UserDefaults.standard.set(self.userName, forKey: self.kUserName) }
                withAnimation {
                    self.flowState = .setup
                    self.currentPage = 4
                }
            }
        }
    }
    
    func completeOnboarding() {
        loadingMessage = "Logging in..."
        withAnimation { isProcessing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.saveLocally()
            self.isProcessing = false
            self.flowState = .completed
        }
    }
    
    func completeSetup() {
        if monthlyBudget.isEmpty {
            alertMessage = "Please set a monthly bill target."
            showAlert = true
            return
        }
        hideKeyboard()
        loadingMessage = "Personalizing your experience..."
        withAnimation { isProcessing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.saveLocally()
            self.isProcessing = false
            self.flowState = .completed
        }
    }
    
    private func saveLocally() {
        if !self.userName.isEmpty { UserDefaults.standard.set(self.userName, forKey: self.kUserName) }
        UserDefaults.standard.set(self.hasSolar, forKey: self.kHasSolar)
        UserDefaults.standard.set(self.dailyRoutine, forKey: self.kRoutine)
        UserDefaults.standard.set(self.monthlyBudget, forKey: self.kBudget)
        UserDefaults.standard.set(true, forKey: self.kHasOnboarded)
    }
    
    func nextPage() {
        withAnimation {
            if currentPage < 2 { currentPage += 1 }
            else if currentPage == 2 { currentPage += 1; flowState = .auth }
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
