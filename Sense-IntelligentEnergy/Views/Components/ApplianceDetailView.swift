//
//  ApplianceDetailView.swift
//  Sense-IntelligentEnergy
//
//  Updated: Functional Brightness Slider & Delete Confirmation
//

import SwiftUI

struct ApplianceDetailView: View {
    @Binding var appliance: Appliance
    var onDelete: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    @State private var tempValue: Double = 24
    @State private var brightnessValue: Double = 0.8
    
    // Alert State
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
            List {
                // Section 1: Main Status
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(appliance.name)
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(appliance.isOn ? "Currently On" : "Currently Off")
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: appliance.type.icon)
                            .font(.system(size: 40))
                            .foregroundStyle(appliance.isOn ? getColor(for: appliance.type) : .gray)
                    }
                    .padding(.vertical, 8)
                    
                    Toggle("Power", isOn: $appliance.isOn)
                        .toggleStyle(SwitchToggleStyle(tint: getColor(for: appliance.type)))
                }
                
                // Section 2: Specific Controls
                Section(header: Text("Controls")) {
                    if appliance.type == .airConditioner {
                        acControls
                    } else if appliance.type == .smartLights {
                        lightControls
                    } else {
                        genericControls
                    }
                }
                
                // Section 3: Danger Zone
                Section {
                    Button(role: .destructive, action: {
                        // Trigger Confirmation Alert
                        showDeleteConfirmation = true
                    }) {
                        Text("Remove Device")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("Device Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            // MARK: - Delete Confirmation Alert
            .alert("Remove Device?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Remove", role: .destructive) {
                    onDelete() // Only call the actual delete logic here
                }
            } message: {
                Text("Are you sure you want to remove '\(appliance.name)'? This action cannot be undone.")
            }
        }
        .onAppear {
            // Load initial values from model
            switch appliance.details {
            case .ac(let temp, _):
                tempValue = Double(temp)
            case .smartLights(let brightness):
                brightnessValue = brightness
            default: break
            }
        }
    }
    
    // MARK: - Subviews
    
    private var acControls: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Temperature")
                Spacer()
                Text("\(Int(tempValue))°C")
                    .fontWeight(.bold)
            }
            
            Slider(value: $tempValue, in: 16...30, step: 1)
                .tint(.cyan)
                .onChange(of: tempValue) { _, newValue in
                    if case .ac(_, let schedule) = appliance.details {
                        appliance.details = .ac(temperature: Int(newValue), schedule: schedule)
                    }
                }
            
            HStack {
                Text("16°").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("30°").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var lightControls: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Brightness")
                Spacer()
                Text("\(Int(brightnessValue * 100))%")
                    .fontWeight(.bold)
                    .foregroundStyle(.secondary)
            }
            
            // Functional Brightness Slider
            Slider(value: $brightnessValue, in: 0...1)
                .tint(.yellow)
                .onChange(of: brightnessValue) { _, newValue in
                    // Update Model
                    appliance.details = .smartLights(brightness: newValue)
                }
            
            HStack {
                Image(systemName: "sun.min.fill").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "sun.max.fill").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var genericControls: some View {
        Text("No advanced settings available.")
            .foregroundStyle(.secondary)
            .padding(.vertical, 8)
    }
    
    func getColor(for type: ApplianceType) -> Color {
        switch type {
        case .airConditioner: return .cyan
        case .waterGeyser: return .orange
        case .washingMachine: return .blue
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .smartLights: return .yellow
        }
    }
}
