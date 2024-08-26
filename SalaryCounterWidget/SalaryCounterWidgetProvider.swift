import WidgetKit
import SwiftUI

struct SalaryCounterWidgetProvider: AppIntentTimelineProvider {

    func placeholder(in context: Context) -> SalaryCounterWidgetEntry {
        SalaryCounterWidgetEntry(date: Date(), currentEarned: 0.0, progress: 0.0, showCongratulations: false, widgetTypes: WidgetType(id: "", name: ""))
    }

    func snapshot(for configuration: WidgetTypeIntent, in context: Context) async -> SalaryCounterWidgetEntry {
        let startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        let endTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
        let hourlyWage: Double = 25.0
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let entry = SalaryCounterWidgetEntry(date: Date(), currentEarned: earnings.earned, progress: 0.5, showCongratulations: earnings.showCongratulations, widgetTypes: configuration.widgetType)
        return entry
    }

    func timeline(for configuration: WidgetTypeIntent, in context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0

        var entries: [SalaryCounterWidgetEntry] = []
        let currentDate = Date()

        for minuteOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!
            let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
            let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)

            let entry = SalaryCounterWidgetEntry(
                date: entryDate,
                currentEarned: earnings.earned,
                progress: progress,
                showCongratulations: earnings.showCongratulations,
                widgetTypes: configuration.widgetType
            )
            
            print("Generated entry for date: \(entryDate), earnings: \(earnings.earned), progress: \(progress)")

            entries.append(entry)
        }

        // Return a timeline that updates every minute
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!))
    }
}
