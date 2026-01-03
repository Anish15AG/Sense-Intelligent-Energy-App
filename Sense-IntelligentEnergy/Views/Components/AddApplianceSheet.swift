//
//  AddApplianceSheet.swift
//  Sense-IntelligentEnergy
//
//  Updated: Smart Naming Logic & Fixes
//

import SwiftUI

struct AddApplianceSheet: View {
    @ObservedObject var viewModel: AppliancesViewModel
    @Environment(\.dismiss) var dismiss
    
    // Form State
    @State private var selectedType: ApplianceType? = nil
    @State private var deviceName: String = ""
    
    // Logic State
    @State private var isScanning: Bool = false
    @State private var isSuccess: Bool = false
    
    let columns = [GridItem(.adaptive(minimum: 80, maximum: 100), spacing: 20)]
    
    var isValid: Bool {
        return selectedType != nil && !deviceName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if isSuccess {
                    successView
                } else if isScanning {
                    scanningView
                } else {
                    selectionForm
                }
            }
            .navigationTitle("Add Accessory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isScanning && !isSuccess {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            startAddingProcess()
                        }
                        .disabled(!isValid)
                        .fontWeight(.bold)
                    }
                }
            }
        }
    }
    
    private var selectionForm: some View {
        ScrollView {
            VStack(spacing: 24) {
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
                                withAnimation {
                                    updateNameLogic(newType: type)
                                    selectedType = type
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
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
            }
            .padding(.top, 20)
        }
    }
    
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
    }
    
    private var successView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
            }
            .transition(.scale.combined(with: .opacity))
            
            Text("Added Successfully")
                .font(.headline)
                .transition(.opacity)
        }
    }
    
    // MARK: - Logic
    
    // Fix: Smart Name Updating
    func updateNameLogic(newType: ApplianceType) {
        let allDefaultNames = ApplianceType.allCases.map { $0.rawValue }
        
        if deviceName.isEmpty || allDefaultNames.contains(deviceName) {
            deviceName = newType.rawValue
        }
    }
    
    func startAddingProcess() {
        guard let type = selectedType else { return }
        
        withAnimation { isScanning = true }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            viewModel.addDevice(type: type, name: deviceName) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isScanning = false
                    isSuccess = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    dismiss()
                }
            }
        }
    }
}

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
