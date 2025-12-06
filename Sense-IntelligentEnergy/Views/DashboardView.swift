//
//  DashboardView.swift
//  Sense-IntelligentEnergy
//
//  Dashboard/Home tab view displaying savings, usage, recommendations, and quick access
//

import SwiftUI
import Charts

struct DashboardView: View {
    @ObservedObject var viewModel: DashboardViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Savings Ticker
                savingsTicker
                
                // Usage Badge
                usageBadge
                
                // Recommendation Card (conditional)
                if let recommendation = viewModel.recommendation {
                    RecommendationCard(
                        recommendation: recommendation,
                        onAccept: {
                            viewModel.acceptRecommendation(recommendation)
                        },
                        onRemindLater: {
                            viewModel.remindLater(recommendation)
                        }
                    )
                    .animation(.easeInOut(duration: 0.3), value: viewModel.recommendation)
                }
                
                // Usage Chart
                usageChart
                
                // Quick Access Appliances
                quickAccessGrid
                
                Spacer()
            }
            .padding(.top, 16)
        }
        .background(Color(UIColor.systemBackground))
    }
    
    // MARK: - Savings Ticker
    
    private var savingsTicker: some View {
        VStack(spacing: 4) {
            Text("Total Savings")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(viewModel.formattedSavings)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color("Savings"))
                .animation(.easeInOut(duration: 0.3), value: viewModel.totalSavings)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
    
    // MARK: - Usage Badge
    
    private var usageBadge: some View {
        HStack(spacing: 12) {
            // Current usage
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.caption)
                Text(viewModel.formattedUsage)
                    .font(.headline)
            }
            .foregroundColor(.primary)
            
            // Tariff capsule
            Text(viewModel.isPeakTariff ? "Peak" : "Off-Peak")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(viewModel.isPeakTariff ? Color("Peak") : Color.gray)
                )
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Usage Chart
    
    private var usageChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Usage vs Budget")
                .font(.headline)
                .padding(.horizontal, 16)
            
            Chart {
                ForEach(viewModel.usageData) { data in
                    // Budget bar (background)
                    BarMark(
                        x: .value("Time", data.timeLabel),
                        y: .value("Budget", data.budget)
                    )
                    .foregroundStyle(Color.gray.opacity(0.3))
                    
                    // Usage bar (foreground)
                    BarMark(
                        x: .value("Time", data.timeLabel),
                        y: .value("Usage", min(data.usage, data.budget))
                    )
                    .foregroundStyle(Color("Primary"))
                    
                    // Excess usage (if any)
                    if data.usage > data.budget {
                        BarMark(
                            x: .value("Time", data.timeLabel),
                            y: .value("Excess", data.usage - data.budget),
                            stacking: .standard
                        )
                        .foregroundStyle(Color("Peak"))
                    }
                }
            }
            .frame(height: 200)
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Quick Access Grid
    
    private var quickAccessGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Access")
                .font(.headline)
                .padding(.horizontal, 16)
            
            HStack(spacing: 16) {
                ForEach(viewModel.quickAccessAppliances) { appliance in
                    quickAccessApplianceButton(appliance)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func quickAccessApplianceButton(_ appliance: Appliance) -> some View {
        Button(action: {
            viewModel.toggleAppliance(appliance)
        }) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    // Appliance icon
                    Image(systemName: appliance.type.icon)
                        .font(.system(size: 32))
                        .foregroundColor(Color("Primary"))
                        .frame(width: 60, height: 60)
                        .background(
                            Circle()
                                .fill(Color(UIColor.secondarySystemBackground))
                        )
                    
                    // State indicator
                    Text(appliance.isOn ? "🟢" : "⚪")
                        .font(.system(size: 16))
                        .offset(x: 4, y: -4)
                }
                
                // Appliance name
                Text(appliance.type.rawValue)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        let appliancesViewModel = AppliancesViewModel()
        let dashboardViewModel = DashboardViewModel(appliancesViewModel: appliancesViewModel)
        
        return DashboardView(viewModel: dashboardViewModel)
    }
}
