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
            widgetFace: WidgetFace(id: ""))
    }
    
    func snapshot(for configuration: WidgetFaceIntent, in context: Context) async -> SalaryCounterWidgetEntry {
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
            widgetFace: configuration.WidgetFace)
        return entry
    }
    
    func timeline(for configuration: WidgetFaceIntent, in context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
       
        return await generateTimeline(for: configuration, context: context)
    }
    
    // Helper to generate a widget entry
    private func generateEntry(for configuration: WidgetFaceIntent, context: Context) async -> SalaryCounterWidgetEntry {
        let isLockScreen = context.family == .accessoryCircular || context.family == .accessoryRectangular || context.family == .accessoryInline
        let widgetFace = isLockScreen ? WidgetFace(id: "") : configuration.WidgetFace
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        
        // Calculate earnings and other values
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        
        
        return SalaryCounterWidgetEntry(
            date: Date(),
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: progress,
            showCongratulations: earnings.showCongratulations,
            widgetFace: widgetFace
        )
    }
   
    // Helper to generate the timeline
    private func generateTimeline(for configuration: WidgetFaceIntent, context: Context) async -> Timeline<SalaryCounterWidgetEntry> {
        let currentDate = Date()
        var entries: [SalaryCounterWidgetEntry] = []
        
        // Create 60 entries, one for each minute
        for minuteOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!
            let entry = await generateEntry(for: configuration, context: context)
            entries.append(SalaryCounterWidgetEntry(
                date: entryDate,
                startTime: entry.startTime,
                endTime: entry.endTime,
                currentEarned: entry.currentEarned,
                progress: entry.progress,
                showCongratulations: entry.showCongratulations,
                widgetFace: entry.widgetFace
            ))
        }
        
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!))
    }
}
