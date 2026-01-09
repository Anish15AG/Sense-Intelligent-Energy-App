//
//  ImpactDetailView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 09/01/26.
//

import Foundation
import SwiftUI
import Charts

struct ImpactDetailView: View {
    let data: SavingsData
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero Stat
                VStack(spacing: 8) {
                    Text("Total CO₂ Avoided")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(String(format: "%.1f", data.co2Avoided)) kg")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.green)
                }
                .padding(.top, 20)
                
                HStack(spacing: 20) {
                    equivalenceItem(icon: "tree.fill", value: "\(Int(data.co2Avoided * 0.5))", label: "Trees Planted")
                    equivalenceItem(icon: "car.fill", value: "\(Int(data.co2Avoided * 2.5))", label: "Km Not Driven")
                }
                .padding()
                
                // Source Breakdown
                VStack(alignment: .leading, spacing: 16) {
                    Text("Emissions by Source").font(.headline)
                    
                    Chart(data.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { item in
                        SectorMark(
                            angle: .value("Emissions", item.value),
                            innerRadius: .ratio(0.6),
                            angularInset: 2.0
                        )
                        .foregroundStyle(by: .value("Type", item.key.rawValue))
                        .cornerRadius(5)
                    }
                    .frame(height: 250)
                }
                .padding(20)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(20)
                
                Spacer()
            }
            .padding()
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Eco Impact")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func equivalenceItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(.green)
                .padding(12)
                .background(Color.green.opacity(0.1))
                .clipShape(Circle())
            
            Text(value).font(.title3).fontWeight(.bold)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}
