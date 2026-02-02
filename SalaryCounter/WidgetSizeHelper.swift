//
//  WidgetSizeHelper.swift
//  SalaryCounter
//
//  Created for device-aware widget sizing
//

import SwiftUI
import UIKit

/// Helper to get actual widget sizes based on device screen size
struct WidgetSizeHelper {

    /// Get the size of a small widget for the current device
    static func getSmallWidgetSize() -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height

        // iPhone screen sizes and their small widget dimensions
        // Based on iOS Human Interface Guidelines and actual measurements

        // iPhone 16 Pro Max, 15 Pro Max, 14 Pro Max (6.9", 6.7")
        if screenWidth >= 430 {
            return 170
        }
        // iPhone 16 Plus, 15 Plus, 14 Plus (6.7")
        else if screenWidth >= 428 {
            return 170
        }
        // iPhone 16 Pro, 15 Pro, 14 Pro (6.1")
        else if screenWidth >= 393 {
            return 170
        }
        // iPhone 16, 15, 14, 13, 12 (6.1")
        else if screenWidth >= 390 {
            return 169
        }
        // iPhone 13 mini, 12 mini (5.4")
        else if screenWidth >= 375 && screenHeight <= 812 {
            return 155
        }
        // iPhone 11 Pro, X, XS (5.8")
        else if screenWidth >= 375 {
            return 169
        }
        // iPhone SE (4.7")
        else if screenWidth >= 320 {
            return 148
        }
        // Default fallback
        else {
            return 158
        }
    }

    /// Get the corner radius for a small widget (proportional to size)
    static func getWidgetCornerRadius() -> CGFloat {
        let size = getSmallWidgetSize()
        // Standard iOS widget corner radius is roughly 13% of widget size
        return size * 0.133
    }
}

// MARK: - SwiftUI Environment Extension
extension EnvironmentValues {
    var widgetSize: CGFloat {
        WidgetSizeHelper.getSmallWidgetSize()
    }
}
