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
                .foregroundColor(Color.green) // Updated to match brand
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
                    HapticManager.shared.impact(style: .light)
                    onToggle()
                }
            ))
            .labelsHidden()
            .tint(Color.green)
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
    
    // Logic to display relevant details based on device type
    private var detailText: String {
        switch appliance.details {
        case .ac(let temperature, let schedule):
            return "\(temperature)°C • \(schedule)"
        case .washingMachine(let schedule):
            return schedule
        case .geyser(let timerMinutes):
            return "\(timerMinutes) min timer"
        case .smartLights(let brightness):
            return "Brightness: \(Int(brightness * 100))%"
        }
    }
}

// MARK: - Previews (Fixed)
struct ApplianceRow_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ApplianceRow(
                appliance: Appliance(
                    name: "Air Conditioner",
                    type: .airConditioner,
                    roomId: UUID(), // FIX: Added Dummy Room ID
                    isOn: true,
                    details: .ac(temperature: 24, schedule: "Mon–Fri, 8–10 PM")
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Bedroom Light",
                    type: .smartLights,
                    roomId: UUID(), // FIX: Added Dummy Room ID
                    isOn: true,
                    details: .smartLights(brightness: 0.8)
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Washing Machine",
                    type: .washingMachine,
                    roomId: UUID(), // FIX: Added Dummy Room ID
                    isOn: false,
                    details: .washingMachine(schedule: "Today, 11:00 PM")
                ),
                onToggle: {}
            )
        }
        .padding()
    }
}
