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
    
    // Room State
    @State private var isCreatingNewRoom: Bool = false
    @State private var selectedRoomId: UUID? = nil
    
    // New Room Input
    @State private var newRoomName: String = ""
    @State private var newRoomCategory: RoomCategory = .other
    
    // Logic State
    @State private var isScanning: Bool = false
    @State private var isSuccess: Bool = false
    
    let columns = [GridItem(.adaptive(minimum: 80, maximum: 100), spacing: 20)]
    
    var isValid: Bool {
        let isDeviceValid = selectedType != nil && !deviceName.trimmingCharacters(in: .whitespaces).isEmpty
        let isRoomValid = isCreatingNewRoom ? !newRoomName.isEmpty : selectedRoomId != nil
        return isDeviceValid && isRoomValid
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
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
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") { startAddingProcess() }
                            .disabled(!isValid)
                            .fontWeight(.bold)
                    }
                }
            }
            .onAppear {
                if let first = viewModel.rooms.first {
                    selectedRoomId = first.id
                } else {
                    // If no rooms exist, default to Create New
                    isCreatingNewRoom = true
                }
            }
        }
    }
    
    private var selectionForm: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 1. Device Type
                VStack(alignment: .leading, spacing: 12) {
                    Text("Select Device Type").font(.headline).padding(.horizontal)
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(ApplianceType.allCases, id: \.self) { type in
                            DeviceTypeButton(type: type, isSelected: selectedType == type, color: viewModel.color(for: type)) {
                                withAnimation {
                                    updateName(for: type) // FIX: Call new logic
                                    selectedType = type
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 2. Room Selection / Creation
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Location").font(.headline)
                        Spacer()
                        // Allow toggling only if rooms exist
                        if !viewModel.rooms.isEmpty {
                            Button(action: { withAnimation { isCreatingNewRoom.toggle() } }) {
                                Text(isCreatingNewRoom ? "Select Existing" : "Create New")
                                    .font(.subheadline).fontWeight(.medium)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    if isCreatingNewRoom {
                        VStack(spacing: 12) {
                            TextField("Room Name (e.g. Gaming Den)", text: $newRoomName)
                                .padding()
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                                .onChange(of: newRoomName) { newValue in
                                    withAnimation {
                                        newRoomCategory = viewModel.suggestCategory(for: newValue)
                                    }
                                }
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(RoomCategory.allCases, id: \.self) { cat in
                                        Button(action: { newRoomCategory = cat }) {
                                            VStack {
                                                Image(systemName: cat.icon).font(.title3)
                                                Text(cat.rawValue).font(.caption2)
                                            }
                                            .frame(width: 70, height: 60)
                                            .background(newRoomCategory == cat ? Color.blue.opacity(0.1) : Color(UIColor.secondarySystemGroupedBackground))
                                            .cornerRadius(10)
                                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(newRoomCategory == cat ? Color.blue : Color.clear, lineWidth: 2))
                                            .foregroundStyle(newRoomCategory == cat ? Color.blue : .gray)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(viewModel.rooms) { room in
                                    Button(action: { withAnimation { selectedRoomId = room.id } }) {
                                        HStack {
                                            Image(systemName: room.category.icon)
                                            Text(room.name)
                                        }
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 16)
                                        .background(selectedRoomId == room.id ? Color.green : Color(UIColor.secondarySystemGroupedBackground))
                                        .foregroundColor(selectedRoomId == room.id ? .white : .primary)
                                        .cornerRadius(20)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                
                // 3. Name Input
                VStack(alignment: .leading, spacing: 12) {
                    Text("Device Name").font(.headline).padding(.horizontal)
                    TextField("E.g. Main Light", text: $deviceName)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
            }
            .padding(.top, 20)
        }
    }
    
    // FIX: Naming Logic
    private func updateName(for newType: ApplianceType) {
        // If empty, set it
        if deviceName.isEmpty {
            deviceName = newType.rawValue
            return
        }
        
        // If the current name matches ANY of the default types (e.g. "AC", "Geyser")
        // then we assume the user hasn't customized it, so we overwrite it.
        let allDefaults = ApplianceType.allCases.map { $0.rawValue }
        if allDefaults.contains(deviceName) {
            deviceName = newType.rawValue
        }
    }
    
    private var scanningView: some View {
        VStack(spacing: 24) {
            ProgressView().scaleEffect(1.5)
            VStack(spacing: 8) {
                Text("Connecting...").font(.headline)
                Text("Adding to your home").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
    
    private var successView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle().fill(Color.green).frame(width: 80, height: 80)
                Image(systemName: "checkmark").font(.system(size: 40, weight: .bold)).foregroundStyle(.white)
            }
            .transition(.scale.combined(with: .opacity))
            Text("Added Successfully").font(.headline).transition(.opacity)
        }
    }
    
    func startAddingProcess() {
        guard let type = selectedType else { return }
        
        // Handle Room Creation
        var finalRoomId: UUID
        if isCreatingNewRoom {
            if newRoomName.isEmpty { return } // Basic validation
            let newRoom = viewModel.addRoom(name: newRoomName, category: newRoomCategory)
            finalRoomId = newRoom.id
        } else {
            guard let id = selectedRoomId else { return }
            finalRoomId = id
        }
        
        withAnimation { isScanning = true }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            viewModel.addDevice(type: type, name: deviceName, roomId: finalRoomId) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isScanning = false
                    isSuccess = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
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
                    Circle().fill(isSelected ? color : Color(UIColor.secondarySystemGroupedBackground))
                        .frame(width: 60, height: 60).shadow(color: .black.opacity(0.05), radius: 2, y: 1)
                    Image(systemName: type.icon).font(.title2).foregroundStyle(isSelected ? .white : .gray)
                }
                Text(type.rawValue).font(.caption).fontWeight(.medium).foregroundStyle(isSelected ? .primary : .secondary).multilineTextAlignment(.center)
            }
        }
        .scaleEffect(isSelected ? 1.05 : 1.0).animation(.spring(response: 0.3), value: isSelected)
    }
}
