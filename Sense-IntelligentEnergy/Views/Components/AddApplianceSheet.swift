//
//  AddApplianceSheet.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 01/01/26.
//

import Foundation
import SwiftUI

struct AddApplianceSheet: View {
    @ObservedObject var viewModel: AppliancesViewModel
    @Environment(\.dismiss) var dismiss
    
    // Form State
    @State private var selectedType: ApplianceType = .smartLights
    @State private var deviceName: String = ""
    @State private var isScanning: Bool = false // Logic for "Connecting..." state
    
    let columns = [GridItem(.adaptive(minimum: 80, maximum: 100), spacing: 20)]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if isScanning {
                    scanningView
                } else {
                    selectionForm
                }
            }
            .navigationTitle("Add Accessory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isScanning {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            startAddingProcess()
                        }
                        .disabled(deviceName.isEmpty)
                        .fontWeight(.bold)
                    }
                }
            }
        }
    }
    
    // MARK: - Form View
    private var selectionForm: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 1. Device Type Grid
                VStack(alignment: .leading, spacing: 12) {
                    Text("Select Device Type")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(ApplianceType.allCases, id: \.self) { type in
                            DeviceTypeButton(
                                type: type,
                                isSelected: selectedType == type,
                                color: viewModel.color(for: type)
                            ) {
                                selectedType = type
                                // Auto-fill name if empty or default
                                if deviceName.isEmpty || ApplianceType.allCases.map({ $0.rawValue }).contains(deviceName) {
                                    deviceName = type.rawValue
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 2. Name Input
                VStack(alignment: .leading, spacing: 12) {
                    Text("Device Name")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    TextField("E.g. Bedroom Light", text: $deviceName)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding(.top, 20)
        }
    }
    
    // MARK: - Scanning/Loading View
    private var scanningView: some View {
        VStack(spacing: 24) {
            ProgressView()
                .scaleEffect(1.5)
            
            VStack(spacing: 8) {
                Text("Connecting...")
                    .font(.headline)
                Text("Searching for \(deviceName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .transition(.opacity)
    }
    
    // MARK: - Logic
    
    func startAddingProcess() {
        withAnimation {
            isScanning = true
        }
        
        // Call ViewModel to add (it handles the delay)
        viewModel.addDevice(type: selectedType, name: deviceName) {
            // On completion
            dismiss()
        }
    }
}

// Sub-component for the Grid Button
struct DeviceTypeButton: View {
    let type: ApplianceType
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : Color(UIColor.secondarySystemGroupedBackground))
                        .frame(width: 60, height: 60)
                        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
                    
                    Image(systemName: type.icon)
                        .font(.title2)
                        .foregroundStyle(isSelected ? .white : .gray)
                }
                
                Text(type.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}
