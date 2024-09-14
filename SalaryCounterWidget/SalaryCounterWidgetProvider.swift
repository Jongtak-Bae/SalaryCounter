import WidgetKit
import SwiftUI

struct SalaryCounterWidgetProvider: AppIntentTimelineProvider {

    func placeholder(in context: Context) -> SalaryCounterWidgetEntry {
        SalaryCounterWidgetEntry(
            date: Date(),
            startTime: Date(),
            endTime: Date(),
            currentEarned: 0.0,
            progress: 0.0,
            showCongratulations: false,
            widgetTypes: WidgetType(id: "", name: ""))
    }

    func snapshot(for configuration: WidgetTypeIntent, in context: Context) async -> SalaryCounterWidgetEntry {
        let startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        let endTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
        let hourlyWage: Double = 25.0
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let entry = SalaryCounterWidgetEntry(
            date: Date(),
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: 0.5,
            showCongratulations: earnings.showCongratulations,
            widgetTypes: configuration.widgetType)
        return entry
    }

    func timeline(for configuration: WidgetTypeIntent, in context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
       let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0

        var entries: [SalaryCounterWidgetEntry] = []
        let currentDate = Date()
        // if currentDate is still within today and if the hour and minute are both 0, which would indicate midnight.
        let isMidnight = Calendar.current.isDateInToday(currentDate) && Calendar.current.component(.hour, from: currentDate) == 0 && Calendar.current.component(.minute, from: currentDate) == 0

        if isMidnight {
            // Reset currentEarned, showCongratulations, and progress
           
            defaults?.set(0.0, forKey: "currentEarned")
            defaults?.set(false, forKey: "showCongratulations")
            defaults?.set(0.0, forKey: "progress")
            print("Midnight reset triggered. All values have been reset.")
        }

        for minuteOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!
                   
                   let earnings: Double
                   let showCongratulations: Bool
                   let progress: Double
            // check if endTime is before startTime, if so, reset earnings
            if endTime < startTime {
                earnings = 0.0
                showCongratulations = false
                progress = 0.0
                
            }else {
                // Calculate earnings and progress normally
                let calculatedEarnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
                earnings = calculatedEarnings.earned
                showCongratulations = calculatedEarnings.showCongratulations
                
               progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
            }
          
            
            let entry = SalaryCounterWidgetEntry(
                date: entryDate,
                startTime: startTime,
                endTime: endTime,
                currentEarned: isMidnight ? 0.0 : earnings,
                progress: isMidnight ? 0.0 : progress,
                showCongratulations: isMidnight ? false : showCongratulations,
                widgetTypes: configuration.widgetType
            )
            
           
            entries.append(entry)
            print(showCongratulations)
        }
        

        // Return a timeline that updates every minute
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!))
    }
}
