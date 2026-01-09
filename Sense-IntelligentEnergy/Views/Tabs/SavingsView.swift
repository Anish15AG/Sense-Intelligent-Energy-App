//
//  SavingsView.swift
//  Sense-IntelligentEnergy
//
//  Reimagined: Production-grade layout with detailed charts and breakdown.
//

import SwiftUI
import Charts

struct SavingsView: View {
    @ObservedObject var viewModel: SavingsViewModel
    @Environment(\.colorScheme) var colorScheme
    
    // Chart Selection State
    @State private var selectedIndex: Int? = nil
    
    let cardGradient = LinearGradient(
        colors: [Color(hex: "006400"), Color(hex: "2E8B57")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // 1. Header with Menu
                        headerSection
                        
                        // 2. Hero Card
                        totalSavingsCard
                        
                        // 3. Impact Card (Clickable)
                        NavigationLink(destination: ImpactDetailView(data: viewModel.savingsData)) {
                            impactCard
                        }
                        .buttonStyle(.plain)
                        
                        // 4. Interactive Trend Chart
                        trendSection
                        
                        // 5. Breakdown List
                        breakdownSection
                        
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Savings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { viewModel.refreshData() }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.green)
                    }
                }
            }
        }
    }
    
    // MARK: - Components
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Performance")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            
            // ALTERNATIVE: Filter Chip Menu
            Menu {
                Picker("Timeframe", selection: $viewModel.selectedTimeRange) {
                    ForEach(TimeRange.allCases) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(viewModel.selectedTimeRange.rawValue)
                        .fontWeight(.medium)
                    Image(systemName: "chevron.down")
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            }
            .onChange(of: viewModel.selectedTimeRange) { newValue in
                viewModel.changeTimeRange(to: newValue)
            }
        }
    }
    
    private var totalSavingsCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total Saved")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    Text("₹\(String(format: "%.2f", viewModel.savingsData.totalSavings))")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText()) // Animated number change
                }
                Spacer()
                Image(systemName: "indianrupeesign.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white.opacity(0.2))
            }
            
            Divider().background(Color.white.opacity(0.3))
            
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right.circle.fill")
                    Text("12% vs last \(viewModel.selectedTimeRange == .week ? "week" : "period")")
                }
                .font(.caption).fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
                
                Spacer()
                
                // Real Timestamp
                Text("Updated \(viewModel.lastUpdated.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(24)
        .background(cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color.green.opacity(0.3), radius: 15, x: 0, y: 10)
    }
    
    private var impactCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(Color.green.opacity(0.15)).frame(width: 50, height: 50)
                Text("🌱").font(.title)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Environmental Impact").font(.headline).foregroundStyle(.primary)
                Text("**\(String(format: "%.1f", viewModel.savingsData.co2Avoided)) kg** CO₂ avoided").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Interactive Chart
    private var trendSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Trend").font(.headline).padding(.leading, 4)
            
            Chart {
                ForEach(Array(viewModel.savingsData.weeklyTrend.enumerated()), id: \.element.id) { index, data in
                    BarMark(
                        x: .value("Day", data.day),
                        y: .value("Savings", data.amount)
                    )
                    .foregroundStyle(selectedIndex == index ? Color.green.gradient : Color.green.opacity(0.5).gradient)
                    .cornerRadius(6)
                }
                
                if let selectedIndex, selectedIndex < viewModel.savingsData.weeklyTrend.count {
                    RuleMark(x: .value("Selected", viewModel.savingsData.weeklyTrend[selectedIndex].day))
                        .foregroundStyle(Color.gray.opacity(0.3))
                        .offset(yStart: -10)
                        .zIndex(-1)
                        .annotation(position: .top, spacing: 0) {
                            VStack(spacing: 4) {
                                Text("₹\(String(format: "%.1f", viewModel.savingsData.weeklyTrend[selectedIndex].amount))")
                                    .font(.caption).fontWeight(.bold)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Color(UIColor.systemBackground))
                                    .cornerRadius(6)
                                    .shadow(radius: 2)
                            }
                        }
                }
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let x = value.location.x - geometry[proxy.plotAreaFrame].origin.x
                                    if let index: String = proxy.value(atX: x) {
                                        // Find index of this day string
                                        if let idx = viewModel.savingsData.weeklyTrend.firstIndex(where: { $0.day == index }) {
                                            self.selectedIndex = idx
                                        }
                                    }
                                }
                                .onEnded { _ in self.selectedIndex = nil }
                        )
                }
            }
            .frame(height: 220)
            .padding(16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
    
    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Breakdown").font(.headline).padding(.leading, 4)
            VStack(spacing: 16) {
                ForEach(viewModel.savingsData.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { item in
                    breakdownRow(type: item.key, amount: item.value)
                }
            }
            .padding(16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
    
    private func breakdownRow(type: ApplianceType, amount: Double) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: type.icon).foregroundStyle(viewModel.color(for: type)).frame(width: 20)
                Text(type.rawValue).font(.subheadline).fontWeight(.medium)
                Spacer()
                Text("₹\(String(format: "%.0f", amount))").font(.subheadline).fontWeight(.bold)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(UIColor.systemGray6)).frame(height: 8)
                    Capsule().fill(viewModel.color(for: type))
                        .frame(width: geometry.size.width * CGFloat(viewModel.percentage(for: amount)), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

// Keep the Hex Color extension if not already global
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
