//
//  DashboardView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 24/12/25.
//

import SwiftUI
import Charts

struct DashboardView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @Environment(\.colorScheme) var colorScheme
    
    // Binding to control Tab Bar Selection
    @Binding var selectedTab: Int
    
    // MARK: - Themes

    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.green.opacity(colorScheme == .dark ? 0.15 : 0.3),
                Color(UIColor.systemGroupedBackground)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // Chart Gradient
    let chartGradient = LinearGradient(
        colors: [
            Color.green.opacity(0.4),
            Color.green.opacity(0.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // 1. Background Layer
                backgroundGradient
                    .ignoresSafeArea()
                
                // 2. Main Scrollable Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Hero Card
                        heroMetricCard
                        
                        // Chart Card
                        energyTrendChart
                        
                        // Quick Access Grid
                        quickAccessGrid
                        
                        // Spacer for TabBar clearance
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
                
                // 3. Notification Overlay (Floating on top)
                if let rec = viewModel.activeRecommendation {
                    VStack {
                        recommendationOverlay(for: rec)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .zIndex(100)
                        Spacer()
                    }
                    // Padding ensures it doesn't overlap the Large Title when fully expanded
                    .padding(.top, 4)
                }
            }
            // MARK: - Native Navigation Behavior
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large) // Enables the "Health App" scroll behavior
            .toolbar {
                // Bulb Icon (Top Right)
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { viewModel.openNotificationSheet() }) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 22)) // Standard Toolbar size
                                .foregroundStyle(.yellow)
                            
                            // Red Dot Logic
                            if viewModel.hasUnreadNotifications {
                                Circle()
                                    .fill(.red)
                                    .frame(width: 9, height: 9)
                                    .offset(x: 2, y: -2)
                                    .overlay(
                                        Circle()
                                            .stroke(Color(UIColor.systemBackground), lineWidth: 1.5)
                                    )
                            }
                        }
                    }
                }
            }
            // Sheet for "Pending Alerts"
            .sheet(isPresented: $viewModel.showNotificationSheet) {
                NotificationSheetView(viewModel: viewModel)
                    .presentationDetents([.medium, .large])
            }
        }
    }
    
    // MARK: - Components
    
    // Glassmorphic Notification Overlay
    private func recommendationOverlay(for rec: Recommendation) -> some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.2))
                    .frame(width: 40, height: 40)
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
                    .font(.system(size: 18, weight: .semibold))
            }
            
            // Text
            VStack(alignment: .leading, spacing: 2) {
                Text(rec.applianceName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text("Shift to \(rec.suggestedTime)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Actions
            HStack(spacing: 8) {
                Button("Later") {
                    viewModel.remindLater(rec)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                
                Button("Accept") {
                    viewModel.acceptRecommendation(rec)
                }
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.green)
                .clipShape(Capsule())
            }
        }
        .padding(12)
        .background(.ultraThinMaterial) // Translucent "Glass" effect
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
        .padding(.horizontal, 16)
    }
    
    private var heroMetricCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Savings Today")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(viewModel.formattedSavings)
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.green) // Explicit Green
            }
            
            Divider()
                .background(Color.primary.opacity(0.1))
            
            HStack {
                Label(viewModel.formattedUsage, systemImage: "bolt.fill")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Text(viewModel.isPeakTariff ? "Peak Tariff" : "Off-Peak")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .foregroundStyle(.white)
                    .background(viewModel.isPeakTariff ? Color.orange : Color.green)
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        // Subtle shadow to lift it off the gradient
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    private var energyTrendChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Energy Trends")
                .font(.headline)
            
            Chart {
                ForEach(viewModel.usageData) { data in
                    // Filled Area
                    AreaMark(
                        x: .value("Hour", data.hour),
                        y: .value("Usage", data.usage)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(chartGradient)
                    
                    // The Line
                    LineMark(
                        x: .value("Hour", data.hour),
                        y: .value("Usage", data.usage)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color.green)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .hour, count: 6)) { _ in
                    AxisValueLabel(format: .dateTime.hour())
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 220)
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    private var quickAccessGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Access")
                .font(.headline)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(viewModel.quickAccessAppliances) { appliance in
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.toggleAppliance(appliance)
//                            selectedTab = 1 // Navigates to Appliances Tab
                        }
                    }) {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color(UIColor.tertiarySystemGroupedBackground))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: appliance.type.icon)
                                        .font(.title2)
                                        .foregroundStyle(appliance.isOn ? Color.green : .gray)
                                        .symbolEffect(.bounce, value: appliance.isOn)
                                )
                            
                            Text(appliance.type.rawValue)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}
