//
//  Extensions.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import Foundation
import SwiftUI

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


extension Date: RawRepresentable {
    public var rawValue: String {
        self.timeIntervalSinceReferenceDate.description
    }
    
    public init?(rawValue: String) {
        self = Date(timeIntervalSinceReferenceDate: Double(rawValue) ?? 0.0)
    }
}


extension Notification.Name {
    static let userDefaultsChanged = Notification.Name("userDefaultsChanged")
}

func isDifferentDate(from date: Date) -> Bool {
    let now = Date()
    // Check if `now` and the given `date` are on different days
    return !Calendar.current.isDate(now, inSameDayAs: date)
}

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

