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
    
    // Chart Interaction State
    @State private var selectedIndex: Int? = nil
    
    let cardGradient = LinearGradient(
        colors: [
            Color(red: 0.0, green: 0.39, blue: 0.0),
            Color(red: 0.18, green: 0.55, blue: 0.34)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        
                        // The Wallet Card
                        totalSavingsCard
                        
                        // Impact Card
                        NavigationLink(destination: ImpactDetailView(data: viewModel.savingsData)) {
                            impactCard
                        }
                        .buttonStyle(.plain)
                        
                        // Savings Analysis
                        historyChartSection
                        
                        // Breakdown Section
                        breakdownSection
                        
                        Spacer().frame(height: 100)
                    }
                    .padding(16)
                }
                .refreshable {
                    await viewModel.refreshData()
                }
            }
            .navigationTitle("Savings")
        }
    }
    
    // MARK: - Components
    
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
                        .contentTransition(.numericText())
                }
                
                Spacer()
                
                Image(systemName: "indianrupeesign.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white.opacity(0.2))
            }
            
            Divider()
                .background(Color.white.opacity(0.3))
            
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right.circle.fill")
                    Text(viewModel.comparisonText)
                }
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
                
                Spacer()
                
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
    
    private var historyChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Savings Analysis")
                    .font(.headline)
                Spacer()
            }
            
            // Time Selector
            HStack(spacing: 4) {
                ForEach(TimeRange.allCases) { range in
                    Button(action: { viewModel.changeTimeRange(to: range) }) {
                        Text(range.rawValue)
                            .font(.caption)
                            .fontWeight(viewModel.selectedTimeRange == range ? .bold : .regular)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                // Use the same Rich Green for selection
                                viewModel.selectedTimeRange == range ? Color(red: 0.0, green: 0.39, blue: 0.0).opacity(0.1) : Color.clear
                            )
                            .foregroundStyle(
                                viewModel.selectedTimeRange == range ? Color(red: 0.0, green: 0.39, blue: 0.0) : Color.primary
                            )
                            .cornerRadius(8)
                    }
                }
            }
            
            // CHART
            Chart {
                ForEach(Array(viewModel.savingsData.weeklyTrend.enumerated()), id: \.element.id) { index, data in
                    BarMark(
                        x: .value("Period", data.day),
                        y: .value("Amount", data.amount)
                    )
                    .foregroundStyle(
                        selectedIndex == index ?
                        Color(red: 0.0, green: 0.39, blue: 0.0).gradient :
                        Color(red: 0.0, green: 0.39, blue: 0.0).opacity(0.4).gradient
                    )
                    .cornerRadius(4)
                }
                
                if let selectedIndex, selectedIndex < viewModel.savingsData.weeklyTrend.count {
                    RuleMark(x: .value("Cursor", viewModel.savingsData.weeklyTrend[selectedIndex].day))
                        .foregroundStyle(Color.gray.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                        .annotation(position: .top, spacing: 0) {
                            VStack(spacing: 4) {
                                Text("₹\(String(format: "%.0f", viewModel.savingsData.weeklyTrend[selectedIndex].amount))")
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
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let x = value.location.x - geometry[proxy.plotAreaFrame].origin.x
                                    if let index: String = proxy.value(atX: x) {
                                        if let idx = viewModel.savingsData.weeklyTrend.firstIndex(where: { $0.day == index }) {
                                            self.selectedIndex = idx
                                        }
                                    }
                                }
                                .onEnded { _ in self.selectedIndex = nil }
                        )
                }
            }
            .frame(height: 200)
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private var impactCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.0, green: 0.39, blue: 0.0).opacity(0.1))
                    .frame(width: 48, height: 48)
                Text("🌱").font(.title2)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Environmental Impact")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text("\(String(format: "%.1f", viewModel.savingsData.co2Avoided)) kg CO₂ Avoided")
                    .font(.headline)
                    .foregroundStyle(Color(red: 0.0, green: 0.39, blue: 0.0))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Breakdown").font(.headline)
            
            VStack(spacing: 16) {
                ForEach(viewModel.savingsData.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { item in
                    breakdownRow(type: item.key, amount: item.value)
                }
            }
            .padding(20)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 24))
        }
    }
    
    private func breakdownRow(type: ApplianceType, amount: Double) -> some View {
        VStack(spacing: 8) {
            HStack {
                Label(type.rawValue, systemImage: type.icon)
                    .font(.subheadline)
                    .foregroundStyle(viewModel.color(for: type))
                Spacer()
                Text("₹\(String(format: "%.0f", amount))")
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.gray.opacity(0.1)).frame(height: 6)
                    Capsule().fill(viewModel.color(for: type))
                        .frame(width: geometry.size.width * CGFloat(viewModel.percentage(for: amount)), height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}
