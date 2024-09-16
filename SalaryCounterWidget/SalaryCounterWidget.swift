import WidgetKit
import SwiftUI
   
    struct SalaryCounterWidget: Widget {
        
        let kind: String = "SalaryCounterWidget"
        
        var body: some WidgetConfiguration {
            
            AppIntentConfiguration(
                kind: kind,
                intent: WidgetFaceIntent.self,
                provider: SalaryCounterWidgetProvider()
                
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



   
    struct LockScreenWidget: Widget {
        
        let kind: String = "LockScreenWidget"
        
        var body: some WidgetConfiguration {
            
          AppIntentConfiguration(
                kind: kind,
                intent: WidgetFaceIntent.self,
                provider: SalaryCounterWidgetProvider()
                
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



    
    
    
    
    
  
    
    
    

