//
//  AppliancesView.swift
//  Sense-IntelligentEnergy
//
//  Updated: Safe Binding to prevent "Index out of range" crash
//

import SwiftUI

struct AppliancesView: View {
    @ObservedObject var viewModel: AppliancesViewModel
    @State private var showAddSheet = false
    @State private var selectedAppliance: Appliance?
    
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
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.appliances) { appliance in
                                ApplianceTile(
                                    appliance: appliance,
                                    color: viewModel.color(for: appliance.type),
                                    onToggle: {
                                        viewModel.toggleAppliance(appliance)
                                    },
                                    onTapBody: {
                                        selectedAppliance = appliance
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
            // Add Device Sheet
            .sheet(isPresented: $showAddSheet) {
                AddApplianceSheet(viewModel: viewModel)
                    .presentationDetents([.medium, .large])
            }
            // Detail Sheet (Crash Fixed)
            .sheet(item: $selectedAppliance) { item in
                // Find index of the selected item
                if let index = viewModel.appliances.firstIndex(where: { $0.id == item.id }) {
                    // Create a "Safe Binding" that won't crash if index becomes invalid during delete
                    let safeBinding = Binding<Appliance>(
                        get: {
                            // Verify index is still valid before reading
                            if viewModel.appliances.indices.contains(index) {
                                return viewModel.appliances[index]
                            } else {
                                return item // Return static copy if deleted (prevents crash)
                            }
                        },
                        set: { newValue in
                            // Verify index is valid before writing
                            if viewModel.appliances.indices.contains(index) {
                                viewModel.appliances[index] = newValue
                            }
                        }
                    )
                    
                    ApplianceDetailView(
                        appliance: safeBinding,
                        onDelete: {
                            // 1. Close the sheet first
                            selectedAppliance = nil
                            
                            // 2. Delete data after delay (Animation safety)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                viewModel.deleteAppliance(item)
                            }
                        }
                    )
                    .presentationDetents([.medium, .large])
                }
            }
        }
    }
    
    // Empty State Component
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "powerplug.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.gray.opacity(0.3))
                .padding()
                .background(
                    Circle().fill(Color.gray.opacity(0.1)).frame(width: 120, height: 120)
                )
            
            VStack(spacing: 8) {
                Text("No Devices Found")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text("Tap the + button above to add your first smart appliance.")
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

// Tile Component
struct ApplianceTile: View {
    let appliance: Appliance
    let color: Color
    let onToggle: () -> Void
    let onTapBody: () -> Void
    
    var body: some View {
        Button(action: onTapBody) {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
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
                    
                    // Independent Toggle Button
                    Button(action: onToggle) {
                        Capsule()
                            .fill(appliance.isOn ? color : Color(UIColor.systemGray4))
                            .frame(width: 48, height: 28)
                            .overlay(
                                Circle()
                                    .fill(.white)
                                    .padding(2)
                                    .offset(x: appliance.isOn ? 10 : -10)
                            )
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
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
            .frame(height: 160)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(appliance.isOn ? color.opacity(0.5) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
