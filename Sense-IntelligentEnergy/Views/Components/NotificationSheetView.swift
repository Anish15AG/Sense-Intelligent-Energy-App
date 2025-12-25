//
//  NotificationSheetView.swift
//  Sense-IntelligentEnergy
//
//  Created by Anish  on 24/12/25.
//

import Foundation
import SwiftUI

struct NotificationSheetView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.pendingRecommendations.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 50))
                            .foregroundStyle(.secondary)
                        Text("No pending alerts")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    List {
                        ForEach(viewModel.pendingRecommendations) { rec in
                            RecommendationRow(recommendation: rec, onAccept: {
                                viewModel.acceptFromSheet(rec)
                            })
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// Simple Row Component for the Sheet
struct RecommendationRow: View {
    let recommendation: Recommendation
    let onAccept: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(recommendation.applianceName)
                    .font(.headline)
                Spacer()
                Text("Save ₹\(Int(recommendation.savingsAmount))")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(6)
                    .background(Color.green.opacity(0.2))
                    .foregroundStyle(.green)
                    .clipShape(Capsule())
            }
            
            Text("Shift to \(recommendation.suggestedTime)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Button(action: onAccept) {
                Text("Accept")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .cornerRadius(8)
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 4)
    }
}
