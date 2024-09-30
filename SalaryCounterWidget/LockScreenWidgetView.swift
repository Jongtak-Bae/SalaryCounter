//
//  LockScreenWidget.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import SwiftUI
import WidgetKit

// MARK: - Circular
struct AccessoryCircularView: View {
    var entry: SalaryCounterWidgetEntry
    
    var body: some View {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        
        if isPremium {
            if !entry.isOff {
                VStack{
                    Gauge(value: entry.progress) {
                        Image(systemName: "dollarsign")
                    }
                    .gaugeStyle(.accessoryCircularCapacity)
                }
                .unredacted()
            } else {
                Text("No work day :)")
            }
           
        } else {
            Text("Get MotivCount+ to use this feature")
        }
       
    }
    
}

// MARK: - Rectangular
struct AccessoryRectangularWidget: View {
    var entry: SalaryCounterWidgetEntry

    var body: some View{
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        
        if isPremium {
            if !entry.isOff {
                VStack(alignment: .leading, spacing: 4){
                    Text("Earned")
                    Text((String(format: "$%.2f", entry.currentEarned)))
                        .font(.title3)
                    
                    Gauge(value: entry.progress){
                        
                    }
                    .gaugeStyle(.accessoryLinearCapacity)
                    .padding(0)
                    
                    
                }
                .unredacted()
            } else {
                Text("No work day :)")
                    .font(.headline)
            }
           
        }else {
            Text("Get MotivCount+ to use this feature")
        }
        
    }
}

// MARK: - Inline
struct AccessoryInlineWidget: View {
    var entry: SalaryCounterWidgetEntry
    var body: some View {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        
        if isPremium {
            if !entry.isOff {
                Text((String(format: "Earned $%.2f", entry.currentEarned)))
                    .unredacted()
            } else {
                Text("No work day :)")
            }
            
        } else {
            Text("Get MotivCount+ to use this feature")
        }
        
    }
}

#Preview("Widget", as: .accessoryInline) {
    LockScreenWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isOff: true, startTime: Date(), endTime: Date(), currentEarned: 85.00, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: ""))
   
}

#Preview("Widget", as: .accessoryRectangular) {
    LockScreenWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isOff: true, startTime: Date(), endTime: Date(), currentEarned: 85.00, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: ""))
   
}


