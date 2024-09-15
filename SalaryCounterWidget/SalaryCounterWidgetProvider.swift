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
       
        // Generate initial entry (check if AppIntent is used based on widget type)
        let entry = await generateEntry(for: configuration, context: context)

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
                   
               
        
                // Calculate earnings and progress normally
                let calculatedEarnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
                earnings = calculatedEarnings.earned
                showCongratulations = calculatedEarnings.showCongratulations
                
               progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
  
        entries.append(entry)
            
           
        

    }
       
        // Return a timeline that updates every minute
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!))
    }
    
    // Helper to generate a widget entry, with or without AppIntent usage
     private func generateEntry(for configuration: WidgetFaceIntent, context: Context) async -> SalaryCounterWidgetEntry {
        
         // Determine if this is a Lock Screen widget or a regular widget
         let isLockScreen = context.family == .accessoryCircular || context.family == .accessoryRectangular || context.family == .accessoryInline
         
         let defaults = UserDefaults(suiteName: "group.salarycounter")
         let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
         let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
         let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0

         // Calculate earnings and other values
         let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
         let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
         // If it's a Lock Screen widget, disable AppIntent by passing default WidgetFace
        let widgetFace = isLockScreen ? WidgetFace(id: "") : configuration.WidgetFace
         // Generate entry based on whether AppIntent should be used
         return SalaryCounterWidgetEntry(
             date: Date(),
             startTime: startTime,
             endTime: endTime,
             currentEarned: earnings.earned,
             progress: progress,
             showCongratulations: earnings.showCongratulations,
             widgetFace: widgetFace // Empty intent for Lock Screen
         )
     }
}
