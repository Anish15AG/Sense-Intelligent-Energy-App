//
//  OnboardingView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 03/01/26.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    // Brand Color
    let brandColor = Color.green
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground).ignoresSafeArea()
            .onTapGesture {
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
                            color: brandColor
                        )
                        .tag(0)
                        
                        OnboardingPage(
                            imageName: "bolt.shield.fill",
                            title: "Powered by DTOE",
                            description: "Our Distributed Task Offloading Engine shifts high-energy tasks to off-peak hours effortlessly.",
                            color: .blue // Keep generic blue just for this specific DTOE illustration if desired, or switch to brandColor
                        )
                        .tag(1)
                        
                        OnboardingPage(
                            imageName: "chart.bar.xaxis",
                            title: "Track & Save",
                            description: "Visualize your consumption trends and set smart budgets to never overpay again.",
                            color: .orange
                        )
                        .tag(2)
                        
                        // SCREEN 4: Auth
                        authView
                            .tag(3)
                        
                        // SCREEN 5: Setup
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
        .alert(isPresented: $viewModel.showAlert) {
            Alert(title: Text("Missing Information"), message: Text(viewModel.alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    // MARK: - Subviews
    
    private var bottomControls: some View {
        HStack {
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
                    .background(Color.blue) // Standard interaction blue, or change to brandColor
                    .cornerRadius(22)
            }
        }
        .padding(24)
        .padding(.bottom, 20)
    }
    
    // MARK: - Auth View
    private var authView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 60)
                
                Text(viewModel.isLoginMode ? "Welcome Back" : "Create Account")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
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
                
                Button(action: { viewModel.handleAuth() }) {
                    Text(viewModel.isLoginMode ? "Log In" : "Sign Up")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(brandColor)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
                HStack {
                    Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                    Text("OR").font(.caption).foregroundStyle(.secondary)
                    Rectangle().frame(height: 1).foregroundStyle(.gray.opacity(0.3))
                }
                .padding(.horizontal)
                
                VStack(spacing: 12) {
                    socialButton(icon: "apple.logo", text: "Continue with Apple")
                    socialButton(icon: "globe", text: "Continue with Google")
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: {
                    withAnimation { viewModel.isLoginMode.toggle() }
                }) {
                    Text(viewModel.isLoginMode ? "Don't have an account? **Sign Up**" : "Already have an account? **Log In**")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
                .padding(.bottom, 30)
            }
        }
    }
    
    // MARK: - Setup View (Smart Personalization)
    private var setupView: some View {
        ScrollView {
            VStack(spacing: 30) {
                Spacer(minLength: 40)
                
                VStack(spacing: 8) {
                    Text("Personalize Your Savings")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("We use this to optimize your engine.")
                        .foregroundStyle(.secondary)
                }
                
                // 1. Solar Panels (Boolean)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Do you have Solar Panels?")
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 12) {
                        selectionCard(
                            title: "Yes, I do",
                            icon: "sun.max.fill",
                            isSelected: viewModel.hasSolar,
                            action: { viewModel.hasSolar = true }
                        )
                        selectionCard(
                            title: "No, I don't",
                            icon: "cloud.fill",
                            isSelected: !viewModel.hasSolar,
                            action: { viewModel.hasSolar = false }
                        )
                    }
                }
                .padding(.horizontal)
                
                // 2. Daily Routine (Enum)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Typical Daily Routine")
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 12) {
                        selectionCard(
                            title: "Home All Day",
                            icon: "house.fill",
                            isSelected: viewModel.dailyRoutine == "Home All Day",
                            action: { viewModel.dailyRoutine = "Home All Day" }
                        )
                        selectionCard(
                            title: "Work 9-5",
                            icon: "briefcase.fill",
                            isSelected: viewModel.dailyRoutine == "9-5 Work",
                            action: { viewModel.dailyRoutine = "9-5 Work" }
                        )
                    }
                }
                .padding(.horizontal)
                
                // 3. Bill Target (Numeric)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Monthly Bill Target")
                        .fontWeight(.semibold)
                    
                    HStack {
                        Text("₹").font(.title2).fontWeight(.bold).foregroundStyle(.secondary)
                        TextField("e.g. 2500", text: $viewModel.monthlyBudget)
                            .font(.title2)
                            .fontWeight(.bold)
                            .keyboardType(.numberPad)
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(brandColor.opacity(0.3), lineWidth: 1))
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: { viewModel.completeSetup() }) {
                    Text("Complete Setup")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(brandColor)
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
            Text(viewModel.loadingMessage)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Components
    
    // Updated Card Component for "Smart Selection"
    func selectionCard(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? brandColor : .gray)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(isSelected ? brandColor.opacity(0.1) : Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? brandColor : Color.clear, lineWidth: 2)
            )
        }
    }
    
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
