import WidgetKit
import SwiftUI

struct AppIntentProvider: AppIntentTimelineProvider {
    
    func placeholder(in context: Context) -> SalaryCounterWidgetEntry {
        SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: Date(),
            endTime: Date(),
            currentEarned: 0.0,
            progress: 0.0,
            showCongratulations: false,
            widgetFace: WidgetFace(id: ""))
    }
    
    func snapshot(for configuration: WidgetFaceIntent, in context: Context) async -> SalaryCounterWidgetEntry {
        let startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        let endTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
        let hourlyWage: Double = 25.0
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let entry = SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: 0.5,
            showCongratulations: earnings.showCongratulations,
            widgetFace: configuration.WidgetFace)
        return entry
    }
    
    func timeline(for configuration: WidgetFaceIntent, in context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
        
        return await generateTimeline(for: configuration, context: context)
    }
    
 // MARK: - Functions
    // Helper to generate a widget entry
    private func generateEntry(for configuration: WidgetFaceIntent, context: Context) async -> SalaryCounterWidgetEntry {
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") as? Bool ?? false        //get slectedWorkdays from userdefaults
        var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            // Convert [String] back to Set<DayOfWeek>
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        }else {
            print("selectedWorkdays are not found")
        }
        
        // Calculate earnings and other values
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        
        
        let isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
        
        
        return SalaryCounterWidgetEntry(
            date: Date(), isPremium: isPremium,
            isOff: isOff,
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: progress,
            showCongratulations: earnings.showCongratulations,
            widgetFace: configuration.WidgetFace
        )
    }
    
    // Helper to generate the timeline
    private func generateTimeline(for configuration: WidgetFaceIntent, context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
        let currentDate = Date()
        var entries: [SalaryCounterWidgetEntry] = []

        // Get shared data from UserDefaults
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        }

        // Create 60 entries, one for each minute
        for minuteOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!

            // Calculate values for THIS specific entry time
            let earnings = EarningsCalculator.calculateCurrentEarned(
                startTime: startTime,
                endTime: endTime,
                hourlyWage: hourlyWage,
                currentTime: entryDate
            )
            let progress = ProgressCalculator.calculateProgress(
                startTime: startTime,
                endTime: endTime,
                currentTime: entryDate
            )
            let isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)

            entries.append(SalaryCounterWidgetEntry(
                date: entryDate,
                isPremium: isPremium,
                isOff: isOff,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earnings.earned,
                progress: progress,
                showCongratulations: earnings.showCongratulations,
                widgetFace: configuration.WidgetFace
            ))
        }

        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!))
    }
    
    
    
    // Function to check if today is a workday
    private func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
        let today = getTodayDayOfWeek()
        return selectedWorkdays.contains(today)
    }
    
    // Function to get today's day of the week as DayOfWeek enum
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
        default: return .monday // Default case
        }
    }
    
}
