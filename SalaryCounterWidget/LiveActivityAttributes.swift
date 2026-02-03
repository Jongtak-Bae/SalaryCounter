//
//  LiveActivityAttributes.swift
//  SalaryCounter
//
//  Created by Claude Code on 2026-02-02.
//
//  IMPORTANT: This file must be added to BOTH the main app target AND the widget extension target
//

import Foundation
import ActivityKit

struct SalaryCounterWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var lastUpdateTime: Date
        var manualRefreshCount: Int  // For forcing UI updates
    }

    var workdayStartTime: Date
    var workdayEndTime: Date
    var hourlyWage: Double
    var workdayName: String
    var currencySymbol: String
}
