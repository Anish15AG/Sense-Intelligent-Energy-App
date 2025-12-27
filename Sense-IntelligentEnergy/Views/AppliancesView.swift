//
//  AppliancesView.swift
//  Sense-IntelligentEnergy
//
//  View for the Appliances tab
//  Displays all connected appliances with controls
//

import SwiftUI

struct AppliancesView: View {
    @ObservedObject var viewModel: AppliancesViewModel
    
    // Grid Configuration: 2 flexible columns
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
            .navigationTitle("Appliances")
            .toolbar {
                // The "+" Button
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        viewModel.addMockAppliance()
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Color.green)
                    }
                }
            }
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
                    
                    // Native Toggle Switch
                    // We use a non-interactive image/capsule here visually,
                    // or a real toggle that passes the tap through.
                    // To look like the reference, let's use a Status Indicator or Toggle.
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
