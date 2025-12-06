//
//  RecommendationCard.swift
//  Sense-IntelligentEnergy
//
//  Reusable component for displaying DTOE recommendations
//

import SwiftUI

struct RecommendationCard: View {
    let recommendation: Recommendation
    let onAccept: () -> Void
    let onRemindLater: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Smart Recommendation")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }
            
            // Appliance and time
            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.applianceName)
                    .font(.title3)
                    .fontWeight(.semibold)
                
                HStack {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text("Suggested time: \(recommendation.suggestedTime)")
                        .font(.body)
                }
                .foregroundColor(.secondary)
            }
            
            // Savings amount
            HStack {
                Image(systemName: "indianrupeesign.circle.fill")
                    .foregroundColor(Color("Savings"))
                Text("Save ₹\(String(format: "%.0f", recommendation.savingsAmount))")
                    .font(.headline)
                    .foregroundColor(Color("Savings"))
            }
            .padding(.vertical, 4)
            
            // Reason
            Text(recommendation.reason)
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    HapticManager.shared.impact()
                    onAccept()
                }) {
                    Text("Accept")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color("Primary"))
                        .cornerRadius(10)
                }
                
                Button(action: onRemindLater) {
                    Text("Remind Later")
                        .font(.headline)
                        .foregroundColor(Color("Primary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.secondarySystemBackground))
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
        .transition(.move(edge: .trailing).combined(with: .opacity))
    }
}

// Preview
struct RecommendationCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            RecommendationCard(
                recommendation: Recommendation(
                    applianceName: "Washing Machine",
                    suggestedTime: "11:00 PM",
                    savingsAmount: 22.0,
                    reason: "Off-peak tariff"
                ),
                onAccept: {},
                onRemindLater: {}
            )
            Spacer()
        }
        .background(Color(UIColor.systemBackground))
    }
}
