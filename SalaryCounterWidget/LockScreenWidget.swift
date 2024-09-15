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
        VStack{
            Gauge(value: entry.progress) {
                Image(systemName: "dollarsign")
            }
            .gaugeStyle(.accessoryCircularCapacity)
        }
        .unredacted()
    }
    
}


struct AccessoryRectangularWidget: View {
    var entry: SalaryCounterWidgetEntry

    var body: some View{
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
    }
}


struct AccessoryInlineWidget: View {
    var entry: SalaryCounterWidgetEntry
    var body: some View {
        Text((String(format: "Earned $%.2f", entry.currentEarned)))
            .unredacted()
    }
}
