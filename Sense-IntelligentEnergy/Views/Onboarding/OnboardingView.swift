//
//  OnboardingView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import Foundation
import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground).ignoresSafeArea()
            
            if viewModel.isSettingUp {
                // MARK: - Transition / Loading Screen
                setupLoadingView
                    .transition(.opacity)
            } else {
                // MARK: - Main Content
                VStack {
                    TabView(selection: $viewModel.currentPage) {
                        // MARK: Screen 1 Welcome
                        OnboardingPage(
                            imageName: "leaf.circle.fill",
                            title: "Intelligent Energy",
                            description: "Sense monitors your home, optimizes your usage, and saves you money automatically.",
                            color: .green
                        )
                        .tag(0)
                        
                        // MARK: Screen 2 DTOE Explanation
                        OnboardingPage(
                            imageName: "bolt.shield.fill",
                            title: "Powered by DTOE",
                            description: "Our Distributed Task Offloading Engine shifts high-energy tasks to off-peak hours effortlessly.",
                            color: .blue
                        )
                        .tag(1)
                        
                        // MARK: Screen 3 Setup Form
                        setupFormView
                            .tag(2)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    // Bottom Controls
                    HStack {
                        // Page Indicators
                        HStack(spacing: 8) {
                            ForEach(0..<3) { index in
                                Circle()
                                    .fill(viewModel.currentPage == index ? Color.primary : Color.gray.opacity(0.3))
                                    .frame(width: 8, height: 8)
                            }
                        }
                        
                        Spacer()
                        
                        // Action Button
                        Button(action: {
                            if viewModel.currentPage < 2 {
                                viewModel.nextPage()
                            } else {
                                viewModel.completeOnboarding()
                            }
                        }) {
                            Text(viewModel.currentPage == 2 ? "Get Started" : "Next")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 44)
                                .background(viewModel.currentPage == 2 && viewModel.userName.isEmpty ? Color.gray : Color.blue)
                                .cornerRadius(22)
                        }
                        .disabled(viewModel.currentPage == 2 && viewModel.userName.isEmpty)
                    }
                    .padding(24)
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var setupFormView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 80))
                    .foregroundStyle(.indigo)
                
                Text("Let's get you set up")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("What should we call you?")
                        .font(.headline)
                    TextField("Your Name", text: $viewModel.userName)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 2)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Select your Tariff Plan")
                        .font(.headline)
                    
                    Picker("Tariff", selection: $viewModel.selectedTariff) {
                        Text("Peak / Off-Peak (Time of Use)").tag("Peak/Off-Peak")
                        Text("Fixed Rate").tag("Fixed Rate")
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding(.horizontal)
            
            Spacer()
            Spacer()
        }
        .padding()
    }
    
    private var setupLoadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Setting up your dashboard...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
}

// Reusable Page Component
struct OnboardingPage: View {
    let imageName: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: imageName)
                .font(.system(size: 100))
                .foregroundStyle(color)
                .padding(.bottom, 20)
            
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}
