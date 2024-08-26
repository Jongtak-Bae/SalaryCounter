import SwiftUI
import WidgetKit

struct ContentView: View {
    // Store a flag that triggers if the welcome screen should show in `UserDefaults`.
    @AppStorage("showWelcome") var showWelcome: Bool = true

    var body: some View {
        if showWelcome {
            WelcomeView(showWelcome: $showWelcome)
        } else {
            HomeView()
                .onAppear(){
                    WidgetCenter.shared.reloadAllTimelines() 
                }
             
        }
    }
}

struct HomeView: View {
    
  
    
    
    @AppStorage("monthlyWage") private var monthlyWage: Double = 4000 {
        didSet {
            updateHourlyWage()
        }
    }
    @AppStorage("workHoursPerDay") private var workHoursPerDay: Double = 8{
        didSet {
            updateHourlyWage()
        }
    }
    @AppStorage("workDaysPerWeek") private var workDaysPerWeek: Double = 5{
        didSet {
            updateHourlyWage()
        }
    }
    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    
    
    @State private var showSettings: Bool = false
    @State private var showEdit: Bool = false
    @State private var showGuide: Bool = false
    @State private var showGallery: Bool = false
    @State private var showGuideinSetting: Bool = false
    @State private var progress: Double = 0.0
    
    @State private var selectedWidgetViewList: [String] = []
    
    
    @State private var hourlyWage: Double = 25.0
    
    @State private var currentEarned: Double  = 0.0
    
    @State private var showCongratulation: Bool = false
    
    // Timer that fires every 60 seconds (1 minute)
        private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
 
    var body: some View {
        NavigationStack {
            ScrollView {
               
            
                Spacer()
                if selectedWidgetViewList.count == 1 {
                    HStack {
                        ZStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(Color("Secondary"))
                                .font(.largeTitle)
                            
                            RoundedRectangle(cornerRadius: 25.0)
                                .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                .frame(width: 158, height: 158)
                                .foregroundColor(Color("Secondary"))
                        }
                        .onTapGesture {
                            showGallery = true
                        }
                        .padding()
                        Spacer()
                    }
                } else {
                    LazyVGrid(columns: adaptiveColumn, spacing: 36) {
                        ForEach(selectedWidgetViewList.dropFirst(), id: \.self) { widgetViewName in
                            VStack {
                                
                                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: currentEarned, progress: progress, showCongratulations: showCongratulation, widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName)), id: UUID(), name: widgetViewName)
                                    .frame(width: 158, height: 158)
                                    .background(WidgetBackground(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: 120.00, progress: progress, showCongratulations: false, widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName))))
                                    .cornerRadius(21)
                                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                                    .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 4)
                                
                                
                                
                                    .onTapGesture {
                                        showEdit = true
                                        
                                    }
                                    .contextMenu {
                                        Button {
                                            removeWidgetFromSelected(currentWidgetViewName: widgetViewName)
                                            updateSelectedWidgetListInUserDefaults()
                                        } label: {
                                            Label("Remove Widget", systemImage: "trash")
                                        }
                                    }
                                Text(widgetViewName)
                            }
                        }
                    }
                    }
                    Spacer()
                }
                    .contentMargins(.top, 24, for: .scrollContent)
                    .navigationTitle("")
                    .toolbar {
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button(action: {
                                showEdit = true
                            }) {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.body)
                                    .fontWeight(.bold)
                                    .imageScale(.large)
                                    .foregroundColor(Color("Primary"))
                            }
                            Button(action: {
                                showSettings = true
                            }) {
                                Image(systemName: "gear")
                                    .font(.body)
                                    .fontWeight(.bold)
                                    .imageScale(.large)
                                    .foregroundColor(Color("Primary"))
                            }
                        }
                        ToolbarItem(placement: .topBarLeading) {
                            Button(action: {
                                showGallery = true
                            }) {
                                Image(systemName: "plus")
                                    .font(.body)
                                    .fontWeight(.bold)
                                    .imageScale(.large)
                                    .foregroundColor(Color("Primary"))
                            }
                        }
                    }
                Spacer()
                Button("How to add widgets to your Home Screen") {
                    showGuide = true
                }
                .padding(.bottom)
                Spacer()
            }
        // Trigger the update every time the timer fires
              .onReceive(timer) { _ in
                  currentEarned = calculateCurrentEarned()
                  progress = calculateProgress()
                  showCongratulation = ShowCongratulation()
              }
            .onAppear(){
                WidgetCenter.shared.reloadAllTimelines()
                getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
                getStartAndEndTimeinUserDefaults()
            }
            
            .sheet(isPresented: $showEdit) {
                EditView(
                    monthlyWage: $monthlyWage,
                    workHoursPerDay: $workHoursPerDay,
                    workDaysPerWeek: $workDaysPerWeek,
                    startTime: $startTime,
                    endTime: $endTime,
                    hourlyWage: $hourlyWage
                )
            }
            .sheet(isPresented: $showGallery) {
                GalleryView(currentEarned: $currentEarned, selectedWidgetViewList: $selectedWidgetViewList, progress: $progress, endTime: $endTime)
            }
            .sheet(isPresented: $showGuide) {
                GuideView(showGuideinSetting: $showGuideinSetting)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(showGuideinSetting: $showGuideinSetting)
            }
        }
    
    private func calculateCurrentEarned () -> Double {
        let currentEarned = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        return currentEarned.earned
    }
    
    private func ShowCongratulation () -> Bool {
        let showCongratulation =  EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        return showCongratulation.showCongratulations
    }
    private func calculateProgress () -> Double {
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        return progress
    }
    
   
    
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]
    
    
    
    private func updateHourlyWage() {
        WidgetCenter.shared.reloadAllTimelines() // Reload widgets when wage data changes
        
    }
        
    private func removeWidgetFromSelected(currentWidgetViewName: String) {
        var tempList = selectedWidgetViewList
        tempList.removeAll(where: { $0 == currentWidgetViewName })
        selectedWidgetViewList = tempList
    }
    
    private func updateSelectedWidgetListInUserDefaults() {
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
        //print(defaults.object(forKey: "selectedWidgetViewList") ?? ["not found"])
    }
    
    private func getSelectedWidgetListInUserDefaults(selectedWidgetViewList: [String]){
        
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        
        self.selectedWidgetViewList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? [""]
        
    }
    
    private func getStartAndEndTimeinUserDefaults(){
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        
        startTime = defaults?.object(forKey: "startTime") as? Date ?? Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        endTime = defaults?.object(forKey: "endTime") as? Date ?? Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    }
    
   
    
    
    
    
//    // Function to calculate current earnings
//     private func calculateCurrentEarned() -> Double {
//         
//         if Date() < startTime {
//             return 0.0
//         }
//         let elapsedTime = Date().timeIntervalSince(startTime) // Time elapsed in seconds
//         let elapsedHours = elapsedTime / 3600.0 // Convert to hours
//         currentEarned = elapsedHours * hourlyWage
//         
//         return currentEarned
//     }

    
        
        
        
        
    }
    
    
  
    
   




// Used for creating colors using hex codes.
extension Color {
    init(hex: Int, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: opacity
        )
    }
}


extension Date: RawRepresentable {
    public var rawValue: String {
        self.timeIntervalSinceReferenceDate.description
    }
    
    public init?(rawValue: String) {
        self = Date(timeIntervalSinceReferenceDate: Double(rawValue) ?? 0.0)
    }
}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView().preferredColorScheme(.light)
//    }
//}
