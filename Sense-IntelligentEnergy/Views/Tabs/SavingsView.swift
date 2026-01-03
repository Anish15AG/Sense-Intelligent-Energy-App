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
    
    // MARK: - Theme
    // A rich, money-themed gradient (Deep Green -> Emerald)
    let cardGradient = LinearGradient(
        colors: [Color(hex: "006400"), Color(hex: "2E8B57")], // DarkGreen to SeaGreen
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // 1. Hero Card (The "Wallet")
                        totalSavingsCard
                        
                        // 2. Environmental Impact
                        impactCard
                        
                        // 3. Breakdown Chart
                        breakdownSection
                        
                        // 4. Weekly Trend
                        trendSection
                        
                        // Bottom Spacer
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Savings")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Components
    
    // 1. Hero Card
    private var totalSavingsCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total Saved This Month")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    Text("₹\(String(format: "%.2f", viewModel.savingsData.totalSavings))")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                // Icon Badge
                Image(systemName: "indianrupeesign.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white.opacity(0.2))
            }
            
            Divider()
                .background(Color.white.opacity(0.3))
            
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right.circle.fill")
                    Text("12% from last month")
                }
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
                
                Spacer()
                
                Text("Updated just now")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(24)
        .background(cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        // Premium Shadow
        .shadow(color: Color.green.opacity(0.3), radius: 15, x: 0, y: 10)
    }
    
    // 2. Impact Card
    private var impactCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Text("🌱")
                    .font(.title)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Environmental Impact")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("**\(String(format: "%.1f", viewModel.savingsData.co2Avoided)) kg** CO₂ avoided")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // 3. Breakdown Chart (Horizontal Bars)
    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Savings by Appliance")
                .font(.headline)
                .padding(.leading, 4)
            
            VStack(spacing: 16) {
                // Sort by value (Highest savings first)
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
                Image(systemName: type.icon)
                    .foregroundStyle(viewModel.color(for: type))
                    .frame(width: 20)
                
                Text(type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("₹\(String(format: "%.0f", amount))")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
            }
            
            // Custom Bar using GeometryReader for percentage width
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Color(UIColor.systemGray6))
                        .frame(height: 8)
                    
                    // Fill
                    Capsule()
                        .fill(viewModel.color(for: type))
                        .frame(width: geometry.size.width * CGFloat(viewModel.percentage(for: amount)), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
    
    // 4. Trend Chart (Vertical Bars)
    private var trendSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Trend")
                .font(.headline)
                .padding(.leading, 4)
            
            Chart {
                ForEach(viewModel.savingsData.weeklyTrend) { data in
                    BarMark(
                        x: .value("Day", data.day),
                        y: .value("Savings", data.amount)
                    )
                    .foregroundStyle(Color.green.gradient)
                    .cornerRadius(6)
                }
                
                // Add an average line rule
                RuleMark(y: .value("Average", 22.0))
                    .foregroundStyle(.gray.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                    .annotation(position: .leading, alignment: .bottom) {
                        Text("Avg")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 220)
            .padding(16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}

// Helper Extension for Hex Colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
