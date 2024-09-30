import WidgetKit
import SwiftUI
#if os(iOS)
 // MARK: - Main Widget
    struct SalaryCounterWidget: Widget {
        
        let kind: String = "SalaryCounterWidget"
        
        var body: some WidgetConfiguration {
            
            AppIntentConfiguration(
                kind: kind,
                intent: WidgetFaceIntent.self,
                provider: AppIntentProvider()
                
            ) { entry in
                WidgetViewFamily(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground(entry: entry)
                }
                
            }
            
            .contentMarginsDisabled()
            .configurationDisplayName("MotivCount")
            .description("Displays the current earnings.")
            .supportedFamilies([
                .systemSmall
            ])
            
        }
        
    }
#endif

// MARK: - Lock Screen Widget
    struct LockScreenWidget: Widget {
        
        let kind: String = "LockScreenWidget"
        
        var body: some WidgetConfiguration {
            
          StaticConfiguration(
                kind: kind,
                provider: StaticProvider()
                
            ) { entry in
                WidgetViewFamily(entry: entry)
            }
    
            .configurationDisplayName("Lock Screen Widget")
            .description("Displays the current earnings.")
            .supportedFamilies([
                .accessoryCircular,
                .accessoryRectangular,
                .accessoryInline               
            ])
            
        }
        
    }



    
    
    
    
    
  
    
    
    

