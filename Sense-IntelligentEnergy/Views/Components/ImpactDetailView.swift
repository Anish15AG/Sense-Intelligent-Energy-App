//
//  ImpactDetailView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 09/01/26.
//

import SwiftUI
import Charts

struct ImpactDetailView: View {
    let data: SavingsData
    
    // Selection State
    @State private var selectedSlice: ApplianceType? = nil
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // Hero Stat
                VStack(spacing: 6) {
                    Text("Total CO₂ Reduction")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    Text("\(String(format: "%.1f", data.co2Avoided)) kg")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        // Use consistent Rich Green
                        .foregroundStyle(Color(red: 0.0, green: 0.39, blue: 0.0))
                    
                    Text("CO₂ Emissions Avoided")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 24)
                
                // Real World Equivalents
                VStack(alignment: .leading, spacing: 12) {
                    Text("Real World Equivalent")
                        .font(.headline)
                        .padding(.leading, 8)
                    
                    HStack(spacing: 16) {
                        equivalenceItem(
                            icon: "tree.fill",
                            value: "\(Int(data.co2Avoided * 0.5))",
                            label: "Trees Planted",
                            color: Color(red: 0.0, green: 0.39, blue: 0.0)
                        )
                        equivalenceItem(
                            icon: "car.fill",
                            value: "\(Int(data.co2Avoided * 2.5))",
                            label: "Km Not Driven",
                            color: .blue
                        )
                    }
                }
                .padding(.horizontal)
                
                // 3. Breakdown Chart
                VStack(alignment: .leading, spacing: 16) {
                    Text("Contribution by Device").font(.headline).padding(.leading, 4)
                        
                    VStack {
                        // Doughnut Chart
                        ZStack {
                            Chart(data.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { item in
                                SectorMark(
                                    angle: .value("Impact", item.value),
                                    innerRadius: .ratio(0.65),
                                    angularInset: 2.0
                                )
                                .foregroundStyle(getColor(for: item.key))
                                .cornerRadius(5)
                                .opacity(selectedSlice == nil || selectedSlice == item.key ? 1.0 : 0.3)
                            }
                            .frame(height: 240)
                            .chartLegend(.hidden)
                            .chartOverlay { proxy in
                                GeometryReader { geo in
                                    Rectangle().fill(.clear).contentShape(Rectangle())
                                        .gesture(
                                            DragGesture(minimumDistance: 0)
                                                .onChanged { value in
                                                    let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                                                    let current = value.location
                                                    let angle = angleOfTouch(center: center, touch: current)
                                                    
                                                    if let match = findSlice(at: angle) {
                                                        self.selectedSlice = match
                                                    }
                                                }
                                                .onEnded { _ in self.selectedSlice = nil }
                                        )
                                }
                            }
                            
                            // Center Info
                            if let selected = selectedSlice, let value = data.breakdown[selected] {
                                VStack(spacing: 4) {
                                    Text(selected.rawValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(Int(value)) kg")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                        
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                            ForEach(data.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { item in
                                Button(action: {
                                    withAnimation {
                                        if selectedSlice == item.key { selectedSlice = nil }
                                        else { selectedSlice = item.key }
                                    }
                                }) {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(getColor(for: item.key))
                                            .frame(width: 10, height: 10)
                                        
                                        Text(item.key.rawValue)
                                            .font(.caption)
                                            .foregroundStyle(selectedSlice == item.key ? .primary : .secondary)
                                            .lineLimit(1)
                                        
                                        if selectedSlice == item.key {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                                .font(.caption2)
                                        }
                                    }
                                    .padding(8)
                                    .background(selectedSlice == item.key ? Color(UIColor.systemGray6) : Color.clear)
                                    .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 16)
                    }
                    .padding(20)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(24)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.bottom, 40)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Eco Analysis")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Helpers
    
    private func angleOfTouch(center: CGPoint, touch: CGPoint) -> Double {
        let dx = touch.x - center.x
        let dy = touch.y - center.y
        var angleRadians = atan2(dy, dx)
        var angleDegrees = angleRadians * 180 / .pi + 90
        if angleDegrees < 0 { angleDegrees += 360 }
        return angleDegrees
    }
    
    private func findSlice(at angle: Double) -> ApplianceType? {
        let total = data.breakdown.values.reduce(0, +)
        let sorted = data.breakdown.sorted(by: { $0.value > $1.value })
        
        var currentAngle: Double = 0
        for item in sorted {
            let sweep = (item.value / total) * 360
            if angle >= currentAngle && angle < (currentAngle + sweep) {
                return item.key
            }
            currentAngle += sweep
        }
        return nil
    }
    
    private func equivalenceItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.1)).frame(width: 44, height: 44)
                Image(systemName: icon).font(.title3).foregroundStyle(color)
            }
            
            VStack(spacing: 2) {
                Text(value).font(.title3).fontWeight(.bold)
                Text(label).font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(20)
    }
    
    func getColor(for type: ApplianceType) -> Color {
        switch type {
        case .airConditioner: return .cyan
        case .washingMachine: return .blue
        case .waterGeyser: return .orange
        case .refrigerator: return .indigo
        case .smartTV: return .purple
        case .smartLights: return .yellow
        case .evCharger: return .green
        case .ceilingFan: return .teal
        case .robotVacuum: return .mint
        case .desktop: return .blue
        case .smartLock: return .gray
        case .securityCamera: return .red
        case .wifiHub: return .secondary
        case .thermostat: return .orange
        }
    }
}
