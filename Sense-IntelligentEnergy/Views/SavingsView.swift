//
//  SavingsView.swift
//  Sense-IntelligentEnergy
//
//  Savings tab view displaying total savings, breakdown by appliance, weekly trend, and CO₂ impact
//

import SwiftUI
import Charts

struct SavingsView: View {
    @ObservedObject var viewModel: SavingsViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Total Savings Display
                totalSavingsHeader
                
                // Breakdown List
                breakdownSection
                
                // Weekly Trend Chart
                weeklyTrendChart
                
                // CO₂ Badge
                co2Badge
                
                Spacer()
            }
            .padding(.top, 16)
        }
        .background(Color(UIColor.systemBackground))
    }
    
    // MARK: - Total Savings Header
    
    private var totalSavingsHeader: some View {
        VStack(spacing: 4) {
            Text("Total Savings")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(formatCurrency(viewModel.savingsData.totalSavings))
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color("Savings"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
    
    // MARK: - Breakdown Section
    
    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Savings by Appliance")
                .font(.headline)
                .padding(.horizontal, 16)
            
            VStack(spacing: 8) {
                ForEach(Array(viewModel.savingsData.breakdown.keys.sorted(by: { type1, type2 in
                    (viewModel.savingsData.breakdown[type1] ?? 0) > (viewModel.savingsData.breakdown[type2] ?? 0)
                })), id: \.self) { applianceType in
                    if let savings = viewModel.savingsData.breakdown[applianceType] {
                        breakdownRow(applianceType: applianceType, savings: savings)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func breakdownRow(applianceType: ApplianceType, savings: Double) -> some View {
        HStack {
            // Appliance icon and name
            HStack(spacing: 12) {
                Image(systemName: applianceType.icon)
                    .font(.title3)
                    .foregroundColor(Color("Primary"))
                    .frame(width: 32)
                
                Text(applianceType.rawValue)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Savings amount
            Text(formatCurrency(savings))
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(Color("Savings"))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(UIColor.secondarySystemBackground))
        )
    }
    
    // MARK: - Weekly Trend Chart
    
    private var weeklyTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Trend")
                .font(.headline)
                .padding(.horizontal, 16)
            
            Chart {
                ForEach(viewModel.savingsData.weeklyTrend) { dailySavings in
                    BarMark(
                        x: .value("Day", dailySavings.day),
                        y: .value("Savings", dailySavings.amount)
                    )
                    .foregroundStyle(Color("Savings"))
                }
            }
            .frame(height: 200)
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - CO₂ Badge
    
    private var co2Badge: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("🌱")
                    .font(.title2)
                
                Text("\(Int(viewModel.savingsData.co2Avoided)) kg CO₂ avoided")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Helper Methods
    
    private func formatCurrency(_ amount: Double) -> String {
        return "₹\(String(format: "%.2f", amount))"
    }
}

// MARK: - Preview

struct SavingsView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = SavingsViewModel()
        
        return SavingsView(viewModel: viewModel)
    }
}
