//
//  ProfileView.swift
//  Sense-IntelligentEnergy
//
//  Refined: Native Sign Out Alert & Removed Redundant Features
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    // State to trigger the confirmation alert
    @State private var showSignOutAlert: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                // SECTION 1: User Account Header
                Section {
                    HStack(spacing: 12) {
                        // Avatar Placeholder
                        ZStack {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 50, height: 50)
                            
                            Text(getInitials(from: viewModel.userName))
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundStyle(.gray)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.userName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Text(viewModel.userEmail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // SECTION 2: Energy Preferences
                Section {
                    // Tariff Picker
                    Picker(selection: $viewModel.selectedTariff) {
                        Text("Time-of-Use (Peak/Off-Peak)").tag("ToD")
                        Text("Fixed Rate").tag("Fixed")
                    } label: {
                        HStack(spacing: 12) {
                            iconView(icon: "bolt.badge.clock.fill", color: .orange)
                            Text("Tariff Plan")
                        }
                    }
                    
                    // Auto-Schedule
                    Toggle(isOn: $viewModel.autoSchedule) {
                        HStack(spacing: 12) {
                            iconView(icon: "calendar.badge.clock", color: .blue)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Auto-Schedule")
                                Text("Shift devices automatically")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("Energy Settings")
                }
                
                // SECTION 3: Notifications
                // Removed Face ID as it adds unnecessary friction for a utility app
                Section {
                    Toggle(isOn: $viewModel.notifyForSavings) {
                        HStack(spacing: 12) {
                            iconView(icon: "bell.badge.fill", color: .red)
                            Text("Savings Alerts")
                        }
                    }
                } header: {
                    Text("Preferences")
                }
                
                // SECTION 4: Support (Hierarchical Navigation)
                Section {
                    NavigationLink(destination: Text("Help Center Placeholder")) {
                        HStack(spacing: 12) {
                            iconView(icon: "questionmark.circle.fill", color: .blue)
                            Text("Help & Support")
                        }
                    }
                    
                    NavigationLink(destination: Text("Privacy Policy Placeholder")) {
                        HStack(spacing: 12) {
                            iconView(icon: "hand.raised.fill", color: .indigo)
                            Text("Privacy Policy")
                        }
                    }
                } header: {
                    Text("Support")
                }
                
                // SECTION 5: Sign Out
                Section {
                    Button(role: .destructive, action: {
                        // Trigger the alert state
                        showSignOutAlert = true
                    }) {
                        Text("Sign Out")
                            .frame(maxWidth: .infinity)
                    }
                } footer: {
                    HStack {
                        Spacer()
                        Text("Sense \(viewModel.appVersion)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.top, 20)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Profile")
            .listStyle(.insetGrouped)
            
            // MARK: - Sign Out Alert Logic
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    viewModel.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
    
    // Helper for consistent icons
    private func iconView(icon: String, color: Color) -> some View {
        Image(systemName: icon)
            .font(.body)
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    // Helper to extract initials
    private func getInitials(from name: String) -> String {
        let components = name.components(separatedBy: " ")
        if let first = components.first?.first, let last = components.last?.first {
            return "\(first)\(last)"
        }
        return ""
    }
}
