//
//  ProgressCalculator.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import Foundation

struct ProgressCalculator {
    static  func calculateProgress(startTime: Date, endTime: Date) -> Double {
        var progress: Double
        let totalTime = endTime.timeIntervalSince(startTime)
        let currentTime = Date().timeIntervalSince(startTime)
  
        //check if now is a new day, if so, reset earnings
        if isDifferentDate(from: startTime) {
            progress = 0
        }
        if currentTime < 0 {
            progress = 0
        } else if currentTime > totalTime {
            progress = 1
        } else {
            progress = CGFloat(currentTime / totalTime)
            return progress
        }
        return progress
    }

}


