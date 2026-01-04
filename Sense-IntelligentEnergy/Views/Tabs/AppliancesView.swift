//
//  AppliancesView.swift
//  Sense-IntelligentEnergy
//
//  Updated: Safe Binding to prevent "Index out of range" crash
//

import SwiftUI

// MARK: - Components

struct ApplianceTile: View {
    let appliance: Appliance
    let color: Color
    let onToggle: () -> Void
    let onTapBody: () -> Void
    
    var body: some View {
        Button(action: onTapBody) {
            VStack(alignment: .leading) {
                // Top Row
                HStack(alignment: .top) {
                    ZStack {
                        // Icon Background
                        Circle()
                            .fill(appliance.isOn ? color : Color(UIColor.systemGray4)) // Slightly darker gray for off state
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: appliance.type.icon)
                            .font(.system(size: 20))
                            .foregroundStyle(appliance.isOn ? .white : .gray)
                            .symbolEffect(.bounce, value: appliance.isOn)
                    }
                    
                    Spacer()
                    
                    // Toggle Switch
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
                
                // Text Info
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
            // FIX: Use 'tertiarySystemGroupedBackground' to contrast against the white Room Card
            .background(Color(UIColor.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            // FIX: Added a subtle border to define the "Box"
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )
            // Highlight border when ON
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

// MARK: - Main View

struct AppliancesView: View {
    @ObservedObject var viewModel: AppliancesViewModel
    @State private var showAddSheet = false
    @State private var selectedAppliance: Appliance?
    
    // UI State
    @State private var showDeleteRoomAlert = false
    @State private var roomToDelete: Room?
    @State private var collapsedRooms: Set<UUID> = []
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Layer 1: App Background (Light Gray)
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                if viewModel.rooms.isEmpty && viewModel.appliances.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            ForEach(viewModel.rooms) { room in
                                roomCard(for: room)
                            }
                            unassignedSection
                        }
                        .padding(16)
                        .padding(.bottom, 100)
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
            .sheet(item: $selectedAppliance) { item in
                detailSheet(for: item)
            }
            .alert("Delete Room?", isPresented: $showDeleteRoomAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let room = roomToDelete {
                        viewModel.deleteRoom(room)
                    }
                }
            } message: {
                Text("This will also delete all devices inside this room.")
            }
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private func roomCard(for room: Room) -> some View {
        let roomDevices = viewModel.appliances.filter { $0.roomId == room.id }
        let isCollapsed = collapsedRooms.contains(room.id)
        
        VStack(spacing: 0) {
            // HEADER
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    if isCollapsed {
                        collapsedRooms.remove(room.id)
                    } else {
                        collapsedRooms.insert(room.id)
                    }
                }
            }) {
                HStack {
                    Image(systemName: room.category.icon)
                        .foregroundStyle(.blue)
                        .font(.title3)
                    
                    Text(room.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Text("\(roomDevices.count)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(Color.blue.opacity(0.8))
                        .clipShape(Circle())
                    
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isCollapsed ? 0 : 90))
                }
                .padding()
                // Layer 2: Room Header (White)
                .background(Color(UIColor.secondarySystemGroupedBackground))
            }
            .contextMenu {
                Button(role: .destructive) {
                    roomToDelete = room
                    showDeleteRoomAlert = true
                } label: {
                    Label("Delete Room", systemImage: "trash")
                }
            }
            
            // CONTENT
            if !isCollapsed {
                VStack {
                    Divider()
                    if roomDevices.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Image(systemName: "square.dashed")
                                    .font(.title)
                                    .foregroundStyle(.secondary.opacity(0.3))
                                Text("No devices yet")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 30)
                            Spacer()
                        }
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(roomDevices) { appliance in
                                ApplianceTile(
                                    appliance: appliance,
                                    color: viewModel.color(for: appliance.type),
                                    onToggle: { viewModel.toggleAppliance(appliance) },
                                    onTapBody: { selectedAppliance = appliance }
                                )
                            }
                        }
                        .padding(16)
                    }
                }
                // Layer 2: Room Content (White)
                .background(Color(UIColor.secondarySystemGroupedBackground))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    @ViewBuilder
    private var unassignedSection: some View {
        let orphanDevices = viewModel.appliances.filter { app in
            !viewModel.rooms.contains(where: { $0.id == app.roomId })
        }
        
        if !orphanDevices.isEmpty {
            VStack(alignment: .leading) {
                Text("Unassigned")
                    .font(.headline)
                    .padding(.horizontal)
                
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(orphanDevices) { appliance in
                        ApplianceTile(
                            appliance: appliance,
                            color: Color.gray,
                            onToggle: { viewModel.toggleAppliance(appliance) },
                            onTapBody: { selectedAppliance = appliance }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private func detailSheet(for item: Appliance) -> some View {
        if let index = viewModel.appliances.firstIndex(where: { $0.id == item.id }) {
            let safeBinding = Binding<Appliance>(
                get: {
                    if viewModel.appliances.indices.contains(index) {
                        return viewModel.appliances[index]
                    }
                    return item
                },
                set: { newValue in
                    if viewModel.appliances.indices.contains(index) {
                        viewModel.appliances[index] = newValue
                    }
                }
            )
            
            ApplianceDetailView(
                appliance: safeBinding,
                onDelete: {
                    selectedAppliance = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        viewModel.deleteAppliance(item)
                    }
                }
            )
            .presentationDetents([.medium, .large])
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "house.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.gray.opacity(0.3))
                .padding()
                .background(Circle().fill(Color.gray.opacity(0.1)).frame(width: 120, height: 120))
            VStack(spacing: 8) {
                Text("Your Home is Empty")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                Text("Tap the + button to create your first room.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 40)
            }
            Button(action: { showAddSheet = true }) {
                Text("Get Started")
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
