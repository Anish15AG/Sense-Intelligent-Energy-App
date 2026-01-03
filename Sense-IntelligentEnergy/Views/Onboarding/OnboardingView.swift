//
//  OnboardingView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground).ignoresSafeArea()
            .onTapGesture {
                // Tap anywhere to dismiss keyboard
                viewModel.hideKeyboard()
            }
            
            if viewModel.isProcessing {
                loadingView
            } else {
                VStack(spacing: 0) {
                    // Paged Content
                    TabView(selection: $viewModel.currentPage) {
                        // SCREENS 1-3: The Tour
                        OnboardingPage(
                            imageName: "leaf.circle.fill",
                            title: "Intelligent Energy",
                            description: "Sense monitors your home, optimizes your usage, and saves you money automatically.",
                            color: .green
                        )
                        .tag(0)
                        
                        OnboardingPage(
                            imageName: "bolt.shield.fill",
                            title: "Powered by DTOE",
                            description: "Our Distributed Task Offloading Engine shifts high-energy tasks to off-peak hours effortlessly.",
                            color: .blue
                        )
                        .tag(1)
                        
                        OnboardingPage(
                            imageName: "chart.bar.xaxis",
                            title: "Track & Save",
                            description: "Visualize your consumption trends and set smart budgets to never overpay again.",
                            color: .orange
                        )
                        .tag(2)
                        
                        // SCREEN 4: Auth (Login/Signup)
                        authView
                            .tag(3)
                        
                        // SCREEN 5: Setup (Only shown after signup)
                        if viewModel.flowState == .setup {
                            setupView
                                .tag(4)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.easeInOut, value: viewModel.currentPage)
                    .onChange(of: viewModel.currentPage) { _ in
                        viewModel.hideKeyboard()
                    }
                    
                    // Bottom Navigation (Only for Tour)
                    if viewModel.currentPage < 3 {
                        bottomControls
                    }
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var bottomControls: some View {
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
            
            Button(action: { viewModel.nextPage() }) {
                Text("Next")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: 100, height: 44)
                    .background(Color.blue)
                    .cornerRadius(22)
            }
        }
        .padding(24)
    }
    
    // MARK: - Auth View (Screen 4)
    private var authView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 40)
                
                // Header
                Text(viewModel.isLoginMode ? "Welcome Back" : "Create Account")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                // Form Fields
                VStack(spacing: 16) {
                    if !viewModel.isLoginMode {
                        inputField(icon: "person", placeholder: "Full Name", text: $viewModel.userName)
                    }
                    
                    inputField(icon: "envelope", placeholder: "Email Address", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    
                    inputField(icon: "lock", placeholder: "Password", text: $viewModel.password, isSecure: true)
                }
                .padding(.horizontal)
                
                // Main Action Button
                Button(action: { viewModel.handleAuth() }) {
                    Text(viewModel.isLoginMode ? "Log In" : "Sign Up")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .disabled(viewModel.email.isEmpty || viewModel.password.isEmpty)
                
                // Divider
                HStack {
                    Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                    Text("OR").font(.caption).foregroundStyle(.secondary)
                    Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                }
                .padding(.horizontal)
                
                // Social Login Buttons
                VStack(spacing: 12) {
                    socialButton(icon: "apple.logo", text: "Continue with Apple")
                    socialButton(icon: "globe", text: "Continue with Google")
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Toggle Mode
                Button(action: {
                    withAnimation { viewModel.isLoginMode.toggle() }
                }) {
                    Text(viewModel.isLoginMode ? "Don't have an account? **Sign Up**" : "Already have an account? **Log In**")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
                .padding(.bottom, 20)
            }
        }
    }
    
    // MARK: - Setup View (Screen 5)
    private var setupView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 40)
                
                VStack(spacing: 8) {
                    Text("Personalize Sense")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Help us optimize your savings.")
                        .foregroundStyle(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 20) {
                    // Tariff Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tariff Plan").fontWeight(.medium)
                        Picker("Tariff", selection: $viewModel.selectedTariff) {
                            Text("Peak / Off-Peak").tag("Peak/Off-Peak")
                            Text("Fixed Rate").tag("Fixed Rate")
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    // Household Size
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Household Size: \(viewModel.householdSize) People").fontWeight(.medium)
                        Stepper(value: $viewModel.householdSize, in: 1...10) {
                            Text("\(viewModel.householdSize) Members")
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    
                    // Budget Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Monthly Energy Budget (₹)").fontWeight(.medium)
                        TextField("e.g. 3000", text: $viewModel.monthlyBudget)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                    }
                }
                .padding()
                
                Spacer()
                
                Button(action: { viewModel.completeSetup() }) {
                    Text("Complete Setup")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text(viewModel.isLoginMode ? "Logging in..." : "Creating your account...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Components
    
    func inputField(icon: String, placeholder: String, text: Binding<String>, isSecure: Bool = false) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.gray)
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    func socialButton(icon: String, text: String) -> some View {
        Button(action: {}) {
            HStack {
                Image(systemName: icon)
                Text(text)
            }
            .fontWeight(.medium)
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

// FIX: Restored this struct which was missing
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
