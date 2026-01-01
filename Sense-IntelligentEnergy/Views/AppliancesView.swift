//
//  AppliancesView.swift
//  Sense-IntelligentEnergy
//
//  Updated: Empty State & Add Device Sheet
//

import SwiftUI

struct AppliancesView: View {
    @ObservedObject var viewModel: AppliancesViewModel
    @State private var showAddSheet = false
    
    // Grid Configuration
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if viewModel.appliances.isEmpty {
                    // MARK: - Empty State
                    emptyStateView
                } else {
                    // MARK: - Appliance Grid
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.appliances) { appliance in
                                ApplianceTile(
                                    appliance: appliance,
                                    color: viewModel.color(for: appliance.type),
                                    onToggle: {
                                        viewModel.toggleAppliance(appliance)
                                    }
                                )
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Appliances")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Color.green)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddApplianceSheet(viewModel: viewModel)
                    .presentationDetents([.medium, .large])
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "powerplug.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.gray.opacity(0.3))
                .padding()
                .background(
                    Circle()
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 120, height: 120)
                )
            
            VStack(spacing: 8) {
                Text("No Devices Found")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text("Tap the + button above to add your appliance.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 40)
            }
            
            Button(action: { showAddSheet = true }) {
                Text("Add Device")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.green)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
        }
    }
}

// MARK: - The Tile Component

struct ApplianceTile: View {
    let appliance: Appliance
    let color: Color
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            VStack(alignment: .leading) {
                // Top Row: Icon and Toggle
                HStack(alignment: .top) {
                    // Icon Circle
                    ZStack {
                        Circle()
                            .fill(appliance.isOn ? color : Color(UIColor.systemGray5))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: appliance.type.icon)
                            .font(.system(size: 20))
                            .foregroundStyle(appliance.isOn ? .white : .gray)
                            .symbolEffect(.bounce, value: appliance.isOn)
                    }
                    
                    Spacer()
                    
                    // Native Toggle Switch (Visual only, button handles tap)
                    Toggle("", isOn: Binding(
                        get: { appliance.isOn },
                        set: { _ in onToggle() }
                    ))
                    .labelsHidden()
                    .tint(color)
                    .scaleEffect(0.8) // Make it slightly smaller to fit
                }
                
                Spacer()
                
                // Bottom Row: Name and Status Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(appliance.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text(appliance.isOn ? "On" : "Off")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .frame(height: 160) // Fixed height for square-ish look
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            // Subtle shadow for depth
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            // Border when active (Optional, adds a nice touch)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(appliance.isOn ? color.opacity(0.5) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(ScaleButtonStyle()) // Adds a press-down animation
    }
}

// Helper for button press animation
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// (Keep your existing ApplianceTile code here or in its own file)
// Note: If you put ApplianceTile in a separate file, remove it from here to avoid duplicates.
