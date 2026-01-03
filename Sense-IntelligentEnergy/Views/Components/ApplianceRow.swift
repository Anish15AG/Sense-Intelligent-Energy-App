//
//  ApplianceRow.swift
//  Sense-IntelligentEnergy
//
//  Reusable component for displaying appliance information in a row
//

import SwiftUI

struct ApplianceRow: View {
    let appliance: Appliance
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: appliance.type.icon)
                .font(.title2)
                .foregroundColor(Color("Primary"))
                .frame(width: 40, height: 40)
            
            // Name and details
            VStack(alignment: .leading, spacing: 4) {
                Text(appliance.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(detailText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Toggle
            Toggle("", isOn: Binding(
                get: { appliance.isOn },
                set: { _ in
                    HapticManager.shared.impact()
                    onToggle()
                }
            ))
            .labelsHidden()
            .tint(Color("Primary"))
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
    
    private var detailText: String {
        switch appliance.details {
        case .ac(let temperature, let schedule):
            return "\(temperature)°C • \(schedule)"
        case .washingMachine(let schedule):
            return schedule
        case .geyser(let timerMinutes):
            return "\(timerMinutes) min timer"
        case .smartLights(brightness: let brightness):
            return "\(brightness)% brightness"
        }
    }
}

// Preview
struct ApplianceRow_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ApplianceRow(
                appliance: Appliance(
                    name: "Air Conditioner",
                    type: .airConditioner,
                    isOn: true,
                    details: .ac(temperature: 24, schedule: "Mon–Fri, 8–10 PM")
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Washing Machine",
                    type: .washingMachine,
                    isOn: false,
                    details: .washingMachine(schedule: "Today, 11:00 PM")
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Water Geyser",
                    type: .waterGeyser,
                    isOn: true,
                    details: .geyser(timerMinutes: 30)
                ),
                onToggle: {}
            )
        }
        .padding()
    }
}
