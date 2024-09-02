//
//  EarningsCalculator.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import Foundation

struct EarningsCalculator {
    static func calculateCurrentEarned(startTime: Date, endTime: Date, hourlyWage: Double) -> (earned: Double, showCongratulations: Bool) {
        let now = Date()

        // Determine if the congratulations message should be shown
        let showCongratulations = now > endTime
        
        // If now is after endTime, calculate the earnings from startTime to endTime
        if now > endTime {
            let timeInterval = endTime.timeIntervalSince(startTime)
            let earned = timeInterval / 3600 * hourlyWage
            return (earned, showCongratulations)
        }

        // If now is before startTime or after endTime, earnings should be 0
        guard now > startTime && now < endTime else {
            return (0.0, showCongratulations)
        }

        // Calculate the time interval between startTime and now
        let timeInterval = now.timeIntervalSince(startTime)

        // Calculate the earnings
        let earned = timeInterval / 3600 * hourlyWage

        return (earned, showCongratulations)
    }
}




