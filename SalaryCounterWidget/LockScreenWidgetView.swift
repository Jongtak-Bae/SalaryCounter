//
//  LockScreenWidget.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import SwiftUI
import WidgetKit


struct AccessoryCircularView: View {
    var entry: SalaryCounterWidgetEntry
    
    var body: some View {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        
        if isPremium {
            VStack{
                Gauge(value: entry.progress) {
                    Image(systemName: "dollarsign")
                }
                .gaugeStyle(.accessoryCircularCapacity)
            }
            .unredacted()
        } else {
            Text("No access")
        }
       
    }
    
}


struct AccessoryRectangularWidget: View {
    var entry: SalaryCounterWidgetEntry

    var body: some View{
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        if isPremium {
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
        }else {
            Text("No access")
        }
        
    }
}


struct AccessoryInlineWidget: View {
    var entry: SalaryCounterWidgetEntry
    var body: some View {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        if isPremium {
            Text((String(format: "Earned $%.2f", entry.currentEarned)))
                .unredacted()
        } else {
            Text("No access")
        }
        
    }
}
