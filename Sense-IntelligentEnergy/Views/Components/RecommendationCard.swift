//
//  RecommendationCard.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 24/12/25.
//

import Foundation
import SwiftUI

struct RecommendationCard: View {
    let recommendation: Recommendation
    let onAccept: () -> Void
    let onRemindLater: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "sparkles")
                    .symbolRenderingMode(.multicolor)
                    .font(.title3)
                
                Text("Recommendation")
                    .font(.headline)
                
                Spacer()
                
                Text("Save ₹\(Int(recommendation.savingsAmount))")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.green.gradient) // Gradient Badge
                    .clipShape(Capsule())
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(recommendation.applianceName)
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Shift to **\(recommendation.suggestedTime)** for off-peak rates.")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            
            // Actions
            HStack(spacing: 12) {
                Button(action: onRemindLater) {
                    Text("Later")
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color(.systemGray5))
                        .foregroundStyle(.primary)
                        .cornerRadius(10)
                }
                
                Button(action: onAccept) {
                    Text("Accept Offer")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.blue.opacity(0.1), lineWidth: 1)
        )
    }
}
