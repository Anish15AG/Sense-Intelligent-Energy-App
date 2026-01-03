//
//  Sense_IntelligentEnergyApp.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 05/12/25.
//

import SwiftUI

@main
struct Sense_IntelligentEnergyApp: App {
    
    //MARK: Check if Onboarding is completed
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                TabBarView()
                    .transition(.opacity)
            } else {
                OnboardingView()
            }
        }
    }
}
