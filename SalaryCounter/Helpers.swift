//
//  Extensions.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import Foundation
import SwiftUI
import UIKit
import WidgetKit

// Used for creating colors using hex codes.
extension Color {
    init(hex: Int, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: opacity
        )
    }
}

//used as an extension of Date type
extension Date: RawRepresentable {
    public var rawValue: String {
        self.timeIntervalSinceReferenceDate.description
    }
    
    public init?(rawValue: String) {
        self = Date(timeIntervalSinceReferenceDate: Double(rawValue) ?? 0.0)
    }
}

// used by Watch Face Intent to fetch data
extension Notification.Name {
    static let userDefaultsChanged = Notification.Name("userDefaultsChanged")
}



//Custom type
enum DayOfWeek: String, CaseIterable, Identifiable {
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"
    case saturday = "Sat"
    case sunday = "Sun"
    
    var id: String { self.rawValue }
}

extension DayOfWeek {
    var localizedName: String {
        return NSLocalizedString(self.rawValue, comment: "Day of the week")
    }
}

enum SalaryType: String, CaseIterable, Identifiable {
    case weekly = "Weekly"
    case biWeekly = "Bi-weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
    
    var id: String { self.rawValue }
}

extension SalaryType {
    var localizedName: String {
        return NSLocalizedString(self.rawValue, comment: "Salary Type")
    }
}

//a shared function that compares now and given startTime & endTime to calculate progress between 0 to 1
struct ProgressCalculator {
    static  func calculateProgress(startTime: Date, endTime: Date, currentTime: Date? = nil) -> Double {
        var progress: Double
        let now = currentTime ?? Date()
        let totalTime = endTime.timeIntervalSince(startTime)
        let currentTimeElapsed = now.timeIntervalSince(startTime)
  
        //check if now is a new day, if so, reset earnings
        if isDifferentDate(from: startTime) {
            progress = 0
        }
        if currentTimeElapsed < 0 {
            progress = 0
        } else if currentTimeElapsed > totalTime {
            progress = 1
        } else {
            progress = CGFloat(currentTimeElapsed / totalTime)
            return progress
        }
        return progress
    }

}

// shared function to calcalate earnings
struct EarningsCalculator {
    static func calculateCurrentEarned(startTime: Date, endTime: Date, hourlyWage: Double, currentTime: Date? = nil) -> (earned: Double, showCongratulations: Bool) {

        let now = currentTime ?? Date()
        
        var earned = 0.0
        var showCongratulations = now > endTime
        
        //check if now is a new day, if so, reset earnings
        if isDifferentDate(from: startTime) {
            earned = 0.0
            showCongratulations = false
        }
       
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
       earned = timeInterval / 3600 * hourlyWage
        
   

        return (earned, showCongratulations)
    }
    
}

// Check if `now` and the given `date` are on different days
func isDifferentDate(from date: Date) -> Bool {
    let now = Date()
    return !Calendar.current.isDate(now, inSameDayAs: date)
}

func getLocalCurrencySymbol() -> String? {
    let locale = Locale.current
    let localCurrencySymbol = locale.currencySymbol

    return localCurrencySymbol
    
}

// MARK: - Global Widget Face Management
func getActiveWidgetFace() -> String {
    let defaults = UserDefaults(suiteName: "group.salarycounter")
    return defaults?.string(forKey: "activeWidgetFace") ?? "Progress Ring"
}

func setActiveWidgetFace(_ faceName: String) {
    let defaults = UserDefaults(suiteName: "group.salarycounter")
    defaults?.set(faceName, forKey: "activeWidgetFace")
    WidgetCenter.shared.reloadAllTimelines()
}

// MARK: - Custom Text Field
struct CustomTextField: View {
    @Binding var text: String
    var placeholder: String
    var icon: String? // Optional: Use an icon or symbol
    var borderColor: Color = Color.gray.opacity(0.5)
    var cornerRadius: CGFloat = 12.0
    var keyboardType: UIKeyboardType = .default
    var textSize: CGFloat = 18.0 // New: Text size for input
    var height: CGFloat = 32.0 // New: Height of the TextField

    var body: some View {
        HStack {
            // Optional icon in front of the text field
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.gray)
            }

            // TextField with customizable text size and height
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .font(.system(size: textSize)) // Set text size
                .padding(.vertical, (height - textSize) / 2) // Adjust vertical padding to match height
                .padding(.horizontal)
                .cornerRadius(cornerRadius)
                .frame(height: height) // Set custom height
        }
        .padding(8)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}
