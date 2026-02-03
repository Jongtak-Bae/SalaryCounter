//
//  LiveActivityManager.swift
//  SalaryCounter
//
//  Created by Claude Code on 2026-02-02.
//
//  IMPORTANT: This file must be added to BOTH the main app target AND the widget extension target
//  in Xcode. Also ensure LiveActivityAttributes.swift is added to both targets.

import Foundation
import ActivityKit
import SwiftUI

@MainActor
class LiveActivityManager {
    static let shared = LiveActivityManager()

    private init() {}

    // MARK: - Public Functions

    func startLiveActivity() async throws {
        // End any existing activities first
        await endLiveActivity()

        // Get configuration from UserDefaults
        let defaults = UserDefaults(suiteName: "group.salarycounter")

        guard let startTime = defaults?.object(forKey: "startTime") as? Date,
              let endTime = defaults?.object(forKey: "endTime") as? Date,
              let hourlyWage = defaults?.double(forKey: "hourlyWage") else {
            print("Failed to load Live Activity configuration from UserDefaults")
            return
        }

        let today = getTodayDayOfWeek()
        let currencySymbol = Locale.current.currencySymbol ?? "$"

        // Create activity attributes
        let attributes = SalaryCounterWidgetAttributes(
            workdayStartTime: startTime,
            workdayEndTime: endTime,
            hourlyWage: hourlyWage,
            workdayName: today.rawValue,
            currencySymbol: currencySymbol
        )

        let initialState = SalaryCounterWidgetAttributes.ContentState(
            lastUpdateTime: Date(),
            manualRefreshCount: 0
        )

        // Start the Live Activity
        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil),
                pushType: nil
            )
            print("Live Activity started with ID: \(activity.id)")
        } catch {
            print("Error starting Live Activity: \(error.localizedDescription)")
            throw error
        }
    }

    func endLiveActivity() async {
        for activity in Activity<SalaryCounterWidgetAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        print("All Live Activities ended")
    }

    func updateLiveActivity() async {
        guard let activity = Activity<SalaryCounterWidgetAttributes>.activities.first else {
            return  // No active Live Activity
        }

        let currentState = activity.content.state
        let newState = SalaryCounterWidgetAttributes.ContentState(
            lastUpdateTime: Date(),
            manualRefreshCount: currentState.manualRefreshCount + 1
        )

        do {
            await activity.update(
                .init(state: newState, staleDate: nil)
            )
            print("✅ Live Activity updated - refresh count: \(newState.manualRefreshCount)")
        } catch {
            print("❌ Error updating Live Activity: \(error)")
        }
    }

    func shouldStartLiveActivityNow() -> Bool {
        let defaults = UserDefaults(suiteName: "group.salarycounter")

        // Check if today is a workday
        guard let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] else {
            return false
        }

        let selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        let today = getTodayDayOfWeek()
        guard selectedWorkdays.contains(today) else {
            return false  // Not a workday
        }

        // Check if within work hours
        guard let startTime = defaults?.object(forKey: "startTime") as? Date,
              let endTime = defaults?.object(forKey: "endTime") as? Date else {
            return false
        }

        let now = Date()
        return now >= startTime && now < endTime
    }

    // MARK: - Helper Functions

    private func getTodayDayOfWeek() -> DayOfWeek {
        let calendar = Calendar.current
        let weekdayIndex = calendar.component(.weekday, from: Date())

        // Convert weekday index to DayOfWeek enum (Sunday is 1 in Calendar)
        switch weekdayIndex {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday
        }
    }
}
