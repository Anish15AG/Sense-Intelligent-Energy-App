//
//  TabBarView.swift
//  Sense-IntelligentEnergy
//
//  Updated to allow programmatic tab switching
//

import SwiftUI

struct TabBarView: View {
    // 1. Add Selection State
    @State private var selectedTab: Int = 0
    
    // ViewModels
    @StateObject private var appliancesViewModel = AppliancesViewModel()
    @StateObject private var savingsViewModel = SavingsViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    
    // Initialize DashboardViewModel with dependencies
    // We use a lazy initialization or passed in init, but StateObject requires autoclosure.
    // Ideally, we pass dependencies in onAppear or via dependency injection.
    @StateObject private var dashboardViewModel = DashboardViewModel()
    
    var body: some View {
        TabView(selection: $selectedTab) { // 2. Bind selection
            
            // Pass the tab selection binding to Dashboard
            DashboardView(
                viewModel: dashboardViewModel,
                selectedTab: $selectedTab
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0) // Tag for identification
            
            AppliancesView(viewModel: appliancesViewModel)
                .tabItem {
                    Label("Appliances", systemImage: "powerplug.fill")
                }
                .tag(1)
            
            SavingsView(viewModel: savingsViewModel)
                .tabItem {
                    Label("Savings", systemImage: "indianrupeesign.circle.fill")
                }
                .tag(2)
            
            ProfileView(viewModel: profileViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
                .tag(3)
        }
        .tint(Color.green) // Global Tint to Green
        .onAppear {
            dashboardViewModel.setAppliancesViewModel(appliancesViewModel)
        }
    }
}
