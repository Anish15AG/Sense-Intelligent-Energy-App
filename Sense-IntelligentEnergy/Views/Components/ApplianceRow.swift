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
            
        // NEW CASES IMPLEMENTED
        case .fan(let speed):
            return "Speed: \(speed)"
            
        case .thermostat(let targetTemp):
            return "Target: \(targetTemp)°C"
            
        case .battery(let level, let status):
            return "\(status) • \(level)% Battery"
            
        case .simple(let status):
            return status
        }
    }
}

// MARK: - Previews (Updated)
struct ApplianceRow_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ApplianceRow(
                appliance: Appliance(
                    name: "Air Conditioner",
                    type: .airConditioner,
                    roomId: UUID(),
                    isOn: true,
                    details: .ac(temperature: 24, schedule: "Mon–Fri, 8–10 PM")
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Living Room Fan",
                    type: .ceilingFan,
                    roomId: UUID(),
                    isOn: true,
                    details: .fan(speed: 3)
                ),
                onToggle: {}
            )
            
            ApplianceRow(
                appliance: Appliance(
                    name: "Front Door",
                    type: .smartLock,
                    roomId: UUID(),
                    isOn: true,
                    details: .battery(level: 85, status: "Locked")
                ),
                onToggle: {}
            )
        }
        .padding()
    }
}
