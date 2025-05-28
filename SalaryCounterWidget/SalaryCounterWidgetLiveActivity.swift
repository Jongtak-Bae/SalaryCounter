//
//  SalaryCounterWidgetLiveActivity.swift
//  SalaryCounterWidget
//
//  Created by Jeong on 2024-07-29.
//

import ActivityKit
import WidgetKit
import SwiftUI
import Foundation

struct SalaryCounterWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var currentEarned: Double
        var progress: Double
        var startTime: Date
        var endTime: Date
        var hourlyWage: Double
    }

    // Fixed non-changing properties about your activity go here!
    
}

struct SalaryCounterWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SalaryCounterWidgetAttributes.self) { context in
            let earnings = EarningsCalculator.calculateCurrentEarned(
                            startTime: context.state.startTime,
                            endTime: context.state.endTime,
                            hourlyWage: context.state.hourlyWage
                        ).earned

            
            HStack{
                VStack(alignment: .leading){
                    Text("Earned")
                        .foregroundStyle(.white.opacity(0.5))
                    HStack(spacing: 0){
                        Text("\(getLocalCurrencySymbol() ?? "$")" )
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                        Text("\(earnings,specifier: "%.2f")")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
                Spacer()
                VStack{
                    ProgressBar3(width: 150, progress: context.state.progress)
                    HStack{
                        Text("\(convertHourToString(time: context.state.startTime ))")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                        Spacer()
                        Text("\(convertHourToString(time: context.state.endTime ))")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                      
                        
                    }
                }
                .frame(width: 150)
                
            }
            .padding()
            .background(Color(hex: 0x2FB90E))
              
         
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Earned")
                        .foregroundStyle(.white.opacity(0.5))
                        .font(.subheadline)
                        .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack{
                        HStack(spacing: 0){
                            Text("\(getLocalCurrencySymbol() ?? "$")" )
                                .font(.title)
                                .fontWeight(.bold)
                            Text("\(context.state.currentEarned, specifier: "%.2f")")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        
                       
                        Spacer()
                        VStack{
                            ProgressBar3(width: 150, progress: context.state.progress)
                            HStack{
                                Text("\(convertHourToString(time: context.state.startTime ))")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.5))
                                Spacer()
                                Text("\(convertHourToString(time: context.state.endTime ))")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.5))
                              
                                
                            }
                        }
                        .frame(width: 150)
                        
                        
                    }
                    .padding(.leading, 8)
                    .padding(.trailing, 8)
                    
                   
                    // more content
                }
            } compactLeading: {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundStyle(.orange)
                    .font(.callout)
                    .padding(.leading, 8)
            } compactTrailing: {
                HStack(spacing: 0){
                    Text("\(getLocalCurrencySymbol() ?? "$")" )
                    Text("\(context.state.currentEarned, specifier: "%.2f")")
                }
                .padding(.trailing, 8)
                
                   
            } minimal: {
                Gauge(value: context.state.progress) {
                    Image(systemName: "dollarsign")
                        .foregroundStyle(.orange)
                }
                .gaugeStyle(.accessoryCircularCapacity)
            }
            //.widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
        
}




//
//struct SalaryCounterWidgetLiveActivity_Previews: PreviewProvider {
//    static let attributes = SalaryCounterWidgetAttributes()
//    static let contentState = SalaryCounterWidgetAttributes.ContentState(currentEarned: 300, progress: 0.5, startTime: Date(), endTime: Date().addingTimeInterval(3000))
//
//    static var previews: some View {
//        attributes
//            .previewContext(contentState, viewKind: .dynamicIsland(.compact))
//            .previewDisplayName("Island Compact")
//        attributes
//            .previewContext(contentState, viewKind: .dynamicIsland(.expanded))
//            .previewDisplayName("Island Expanded")
//        attributes
//            .previewContext(contentState, viewKind: .dynamicIsland(.minimal))
//            .previewDisplayName("Minimal")
//        attributes
//            .previewContext(contentState, viewKind: .content)
//            .previewDisplayName("Notification")
//    }
//}
