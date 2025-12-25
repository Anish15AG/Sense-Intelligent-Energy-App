//
//  ProfileView.swift
//  Sense-IntelligentEnergy
//
//  Profile tab view displaying user preferences, tariff selection, and settings
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Personalized Greeting
                    greetingSection
                    
                    // Tariff Selection
                    tariffSection
                    
                    // Preferences
                    preferencesSection
                    
                    // Help Button
                    helpButton
                    
                    // Mock Mode Caption
                    mockModeCaption
                    
                    Spacer()
                }
                .padding(.top, 16)
            }
            .navigationTitle("Profile")
            .background(Color(UIColor.systemBackground))
        }
    }
    
    // MARK: - Greeting Section
    
    private var greetingSection: some View {
        VStack(spacing: 8) {
            Text("Hi, \(viewModel.userName)!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
    
    // MARK: - Tariff Section
    
    private var tariffSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tariff Plan")
                .font(.headline)
                .padding(.horizontal, 16)
            
            VStack(spacing: 0) {
                Picker("Tariff Plan", selection: $viewModel.selectedTariff) {
                    Text("Time-of-Use (Peak/Off-Peak)").tag("ToD")
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onChange(of: viewModel.selectedTariff) { newValue in
                    viewModel.updateTariff(newValue)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Preferences Section
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preferences")
                .font(.headline)
                .padding(.horizontal, 16)
            
            VStack(spacing: 0) {
                // Notifications Toggle
                Toggle(isOn: $viewModel.notifyForSavings) {
                    HStack(spacing: 12) {
                        Image(systemName: "bell.fill")
                            .font(.title3)
                            .foregroundColor(Color("Primary"))
                            .frame(width: 32)
                        
                        Text("Notify for Savings")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onChange(of: viewModel.notifyForSavings) { _ in
                    viewModel.toggleNotifications()
                }
                
                Divider()
                    .padding(.leading, 60)
                
                // Auto-Schedule Toggle
                Toggle(isOn: $viewModel.autoSchedule) {
                    HStack(spacing: 12) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.title3)
                            .foregroundColor(Color("Primary"))
                            .frame(width: 32)
                        
                        Text("Auto-Schedule")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onChange(of: viewModel.autoSchedule) { _ in
                    viewModel.toggleAutoSchedule()
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Help Button
    
    private var helpButton: some View {
        Button(action: {
            viewModel.showHelp()
        }) {
            HStack(spacing: 12) {
                Text("❓")
                    .font(.title3)
                    .frame(width: 32)
                
                Text("How DTOE works")
                    .font(.body)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Mock Mode Caption
    
    private var mockModeCaption: some View {
        Text("Mock Data Mode • No real login")
            .font(.caption)
            .foregroundColor(.secondary)
            .padding(.top, 8)
    }
}

// MARK: - Preview

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ProfileViewModel()
        
        return ProfileView(viewModel: viewModel)
    }
}
