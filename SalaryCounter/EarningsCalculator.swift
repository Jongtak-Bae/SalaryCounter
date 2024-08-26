//
//  EarningsCalculator.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import Foundation

struct EarningsCalculator {
    static func calculateCurrentEarned(startTime: Date, endTime: Date, hourlyWage: Double) -> (earned: Double, showCongratulations: Bool) {
        let currentTime = Date()
        let calendar = Calendar.current

        // Get the current date and last reset date
        let currentDate = calendar.startOfDay(for: currentTime)
        let lastResetDate = UserDefaults.standard.object(forKey: "lastResetDate") as? Date ?? Date.distantPast
        
        // Check if the current date is different from the last reset date
        if currentDate > lastResetDate {
            // Update the last reset date in UserDefaults
            UserDefaults.standard.set(currentDate, forKey: "lastResetDate")
            
            return (0.0, false) // Reset earnings and congratulations at the start of a new day
        }

        var elapsedTime: TimeInterval
        
        // Check if the current time has passed the endTime
        if currentTime > endTime {
            elapsedTime = endTime.timeIntervalSince(startTime) // Calculate up to the endTime
        } else {
            elapsedTime = currentTime.timeIntervalSince(startTime) // Calculate up to the current time
        }

        let elapsedHours = elapsedTime / 3600.0
        let earned = elapsedHours * hourlyWage

        // Show congratulations if the current time is greater than endTime
        let showCongratulations = currentTime > endTime
        
        return (earned, showCongratulations)
    }
}


