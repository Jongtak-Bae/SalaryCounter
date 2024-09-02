import WidgetKit
import SwiftUI


//struct SalaryCounterWidgetEntryViewFamily: View {
//   
//    @State var entry: SalaryCounterWidgetEntry
//    @State private var progress: Double = 0.0
//    @State private var showCongratulations: Bool = false
//    @State private var currentEarned: Double = 120.0
//    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
//    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
//    
//    
//    // Access to the current widget family
//    @Environment(\.widgetFamily) var widgetFamily
//    
//    var body: some View {
//        SalaryCounterWidgetView(
//            name:entry.widgetTypes.name
//            showCongratulations: entry.showCongratulations,
//            currentEarned: entry.currentEarned,
//            progress: $progress)
//          
////        VStack{
////            switch widgetFamily{
////            case .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge:
////                SalaryCounterWidgetEntryView(name: entry.widgetTypes.id, entry: entry, progress: $progress)
////            case .accessoryCircular:
////                Text("")
////                //AccessoryCircularView(entry: entry,progress: $progress)
////            case .accessoryRectangular:
////                Text("")
////                //AccessoryRectangularWidget(entry: entry,progress: $progress)
////            
////            case .accessoryInline:
////                Text("")
////               // AccessoryInlineWidget(entry: entry, progress: $progress)
////            @unknown default:
////                SalaryCounterWidgetEntryView(name: "", entry: entry, progress: $progress)
////            }
////        }
//        //.containerBackground(.fill.tertiary, for: .widget)
//  
//    }
//    
//    
//    func calculateCurrentEarned(at date: Date = Date()) -> (earned: Double, showCongratulations: Bool) {
//        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
//        let hourlyWage = sharedDefaults?.double(forKey: "hourlyWage")
//       
//        
//        
//        guard let startTime = sharedDefaults?.object(forKey: "startTime") as? Date else {
//            return (0.0, false)
//        }
//        guard let endTime = sharedDefaults?.object(forKey: "endTime") as? Date else {
//            return (0.0, false)
//        }
//
//        if date < startTime {
//            return (0.0, false)
//        }
//      
//    //      let startTime = Date()
//    //    let endTime = Date().addingTimeInterval(17*3600)
//    //    let hourlyWage = 25.0
//            let elapsedTime = Date().timeIntervalSince(startTime) // Time elapsed in seconds
//            let elapsedHours = elapsedTime / 3600.0 // Convert to hours
//        let earned = elapsedHours * (hourlyWage ?? 0.0)
//        
//
//        let showCongratulations = date >= endTime
//        currentEarned = earned
//        
//        return (earned, showCongratulations)
//    }
//    
//}





//func loadUserDefaults() {
//    let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
//    startTime = sharedDefaults?.object(forKey: "startTime") as? Date ?? Date()
//    endTime = sharedDefaults?.object(forKey: "endTime") as? Date ?? Date()
// }
//



 



struct SalaryCounterWidget: Widget {
    
    let kind: String = "SalaryCounterWidget"
    
    var body: some WidgetConfiguration {
       
        AppIntentConfiguration(
            kind: kind,
            intent: WidgetTypeIntent.self,
            provider: SalaryCounterWidgetProvider()
            
        ) { entry in
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: entry.currentEarned, progress: entry.progress, showCongratulations: entry.showCongratulations, widgetTypes: entry.widgetTypes), id: UUID(), name: entry.widgetTypes.name)
                .containerBackground(for: .widget) {
                    WidgetBackground(entry: entry)
                        }
                
        }
        
        .contentMarginsDisabled()
        .configurationDisplayName("MotivCount")
        .description("Displays the current earnings.")
        .supportedFamilies([
            .systemSmall
            
//            .accessoryCircular,
//            .accessoryRectangular,
//            .accessoryInline
            
                
        ])
        
        
    }
    
    
  
    
}


//Store each widget View UI background
struct WidgetBackground: ShapeStyle, View {
    let entry: SalaryCounterWidgetEntry
    
    var colors: [Color] {
        switch entry.widgetTypes.name {
        case "Progress Ring":
            return [Color(hex: 0x46C527), Color(hex: 0x34A318)]
        case "Money Money":
            return [Color(hex: 0x8A56DE), Color(hex: 0x6F3FBE)]
        case "Progress Dot":
            return [Color(hex: 0xE87645), Color(hex: 0xD85821)]
        default:
            return [Color(""), Color("")]
        }
    }
    
    func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}


//struct AccessoryCircularView: View {
//    var entry: SalaryCounterWidgetEntry
//    @Binding var progress: Double
//    var body: some View {
//         VStack{
//             Gauge(value: progress) {
//                 Image(systemName: "dollarsign")
//             }
//             .gaugeStyle(.accessoryCircularCapacity)
//         }
//         .unredacted()
//     }
//    
//}
//
//
//struct AccessoryRectangularWidget: View {
//    var entry: SalaryCounterWidgetEntry
//    @Binding var progress: Double
//    var body: some View{
//        VStack(alignment: .leading, spacing: 4){
//            Text("Earned")
//            Text((String(format: "$%.2f", entry.currentEarned)))
//                .font(.title3)
//                
//            Gauge(value: progress){
//                
//            }
//            .gaugeStyle(.accessoryLinearCapacity)
//            .padding(0)
//            
//
//        }
//        .unredacted()
//    }
//}
//
//
//struct AccessoryInlineWidget: View {
//    var entry: SalaryCounterWidgetEntry
//    @Binding var progress: Double
//    var body: some View {
//        Text((String(format: "Earned $%.2f", entry.currentEarned)))
//            .unredacted()
//    }
//}



