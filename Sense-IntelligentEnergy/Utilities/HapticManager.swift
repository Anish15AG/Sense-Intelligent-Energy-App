//
//  HapticManager.swift
//  Sense-IntelligentEnergy
//
//  Utility class for managing haptic feedback throughout the app
//

import UIKit

/// Singleton manager for haptic feedback
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    /// Triggers impact haptic feedback
    /// - Parameter style: The intensity style of the haptic feedback (default: .medium)
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    /// Triggers notification haptic feedback
    /// - Parameter type: The type of notification feedback (success, warning, or error)
    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
