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
    @Published var userName: String = "John Doe"
    @Published var userEmail: String = "johndoe@example.com"
    @Published var memberSince: String = "Member since 2025"
    
    // MARK: Preferences
    @Published var selectedTariff: String = "ToD"
    @Published var notifyForSavings: Bool = true
    @Published var autoSchedule: Bool = true
    @Published var faceIDEnabled: Bool = true
    
    // MARK: App Info
    let appVersion: String = "1.0.2"
    
    // MARK: Initialization
    init() {
        //Fetch from a Default API once created on the backend level
    }
    
    // MARK: Actions
    func updateTarriff(_ tariff: String) {
        selectedTariff = tariff
        // save to preferences
    }
    
    func signOut() {
        // handle sinout logic
        print("User signed out")
    }
}
