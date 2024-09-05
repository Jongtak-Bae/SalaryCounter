import SwiftUI
import WidgetKit
import StoreKit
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
    @AppStorage("hourlyWage") private var hourlyWage: Double = 25.0 // store hourlywage in appstorage otherwise it gets reset after force quit
    @AppStorage("currentEarned") private var currentEarned: Double = 0.0
    
    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600) {
        didSet {
            saveStartAndEndTimeToUsersDefaults()
          }
    }
    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600){
        didSet {
            saveStartAndEndTimeToUsersDefaults()
          }
    }
    
    
   
    
    @State private var showCongratulations: Bool = false {
        didSet {
              //update widget if showcongratulation is changed
                    WidgetCenter.shared.reloadAllTimelines()
             
      
        }
    }
    
    @State private var progress: Double = 0.0
    
    @State private var selectedWidgetViewList: [String] = []
    
    //toggle subpage on and off
    @State private var showSettings: Bool = false
    @State private var showEdit: Bool = false
    @State private var showGuide: Bool = false
    @State private var showGallery: Bool = false
    @State private var showGuideinSetting: Bool = false
    
    
    // Track when the last reset happened
    @AppStorage("lastResetDate") private var lastResetDate: Date = Date()
    //timer that fires every sec
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]
    
    @StateObject private var store = Store()
    @State private var showProductView = false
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
                                
                                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: currentEarned, progress: progress, showCongratulations: showCongratulations, widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName)), id: UUID(), name: widgetViewName)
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
        // Trigger the update every sec the timer fires
        .onReceive(timer) { _ in
            progress = calculateProgress()
            checkForMidnightReset()
            updateEarnings()
            
        }
        .onAppear(){
            //print("Start Time is \(startTime)")
            checkForDateChange()
            progress = calculateProgress()
            checkForMidnightReset()
            updateEarnings()
            WidgetCenter.shared.reloadAllTimelines()
            getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
            getStartAndEndTimeinUserDefaults()
            //startEarningsCalculation()
            //print("Start Time in userdefaults is \(startTime)")
            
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
    
//    private func startEarningsCalculation() {
//        let now = Date()
//        
//        if now >= startTime && now <= endTime {
//            let earnings = EarningsCalculator.calculateCurrentEarned(
//                startTime: startTime,
//                endTime: endTime,
//                hourlyWage: hourlyWage
//            )
//            currentEarned = earnings.earned
//            showCongratulations = earnings.showCongratulations
//        } else if now < startTime {
//            currentEarned = 0.0
//        } else if now > endTime {
//            if !showCongratulations {
//                currentEarned = EarningsCalculator.calculateCurrentEarned(
//                    startTime: startTime,
//                    endTime: endTime,
//                    hourlyWage: hourlyWage
//                ).earned
//                showCongratulations = true
//            }
//        }
//    }
    private func updateEarnings() {
        // Update currentEarned every sec
       
            let earnings = EarningsCalculator.calculateCurrentEarned(
                startTime: startTime,
                endTime: endTime,
                hourlyWage: hourlyWage
            )
            currentEarned = earnings.earned
            showCongratulations = earnings.showCongratulations
  
    
           
      
        
    }
    private func ShowCongratulation () -> Bool {
        let showCongratulation =  EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        return showCongratulation.showCongratulations
    }
    private func calculateProgress () -> Double {
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        return progress
    }
    
    private func updateHourlyWage() {
        WidgetCenter.shared.reloadAllTimelines() // Reload widgets when wage data changes
        
    }
    
  
    
    private func checkForMidnightReset() {
       
        let now = Date()
        if isMidnight(now: now) && !Calendar.current.isDate(now, inSameDayAs: lastResetDate) {
            resetEarnings()
        }
    }
    
    private func isMidnight(now: Date) -> Bool {
        let components = Calendar.current.dateComponents([.hour, .minute], from: now)
        return components.hour == 0 && components.minute == 0
    }
    
    private func resetEarnings() {
        // Extract the hour and minute components from the current start and end times
        let startHour = Calendar.current.component(.hour, from: startTime)
        let startMinute = Calendar.current.component(.minute, from: startTime)
        let endHour = Calendar.current.component(.hour, from: endTime)
        let endMinute = Calendar.current.component(.minute, from: endTime)
        
        // Create new Date objects for today's date with the extracted hour and minute values
        let now = Date()
        let calendar = Calendar.current
        let todayComponents = calendar.dateComponents([.year, .month, .day], from: now)
        //change the startTime and endtime to be today's time after passing midnight
        if let todayDate = calendar.date(from: todayComponents) {
            startTime = calendar.date(bySettingHour: startHour, minute: startMinute, second: 0, of: todayDate) ?? startTime
            endTime = calendar.date(bySettingHour: endHour, minute: endMinute, second: 0, of: todayDate) ?? endTime
        }
        
        // Reset the earnings and related state
        currentEarned = 0.0
        showCongratulations = false
        progress = 0.0
        lastResetDate = Date()
        print("Earnings reset at midnight.")
        
        // Save updated start and end times
        saveStartAndEndTimeToUsersDefaults()
    }

    // Check if the day has passed and update startTime and endTime if necessary
     private func checkForDateChange() {
         let now = Date()
         let calendar = Calendar.current

         // Check if the current day is different from the day when startTime and endTime were last set
         if !calendar.isDate(now, inSameDayAs: lastResetDate) {
             updateStartAndEndTimesForToday()
         } else {
//             // If it's the same day, load from UserDefaults
//             startTime = storedStartTime
//             endTime = storedEndTime
         }
     }
    // Update startTime and endTime for the current day
      private func updateStartAndEndTimesForToday() {
          let calendar = Calendar.current
          let now = Date()

          // Update startTime and endTime for today
          let todayStartTime = calendar.startOfDay(for: now).addingTimeInterval(9 * 3600)
          let todayEndTime = calendar.startOfDay(for: now).addingTimeInterval(17 * 3600)

          startTime = todayStartTime
          endTime = todayEndTime

          // Save to UserDefaults
          saveStartAndEndTimeToUsersDefaults()
          lastResetDate = now

          print("startTime and endTime updated for the new day.")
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
        saveStartAndEndTimeToUsersDefaults()// on the frist lanuch, userdefault doesn't have startTime and endTime
    }
    
    private func saveStartAndEndTimeToUsersDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(startTime, forKey: "startTime")
        defaults?.set(endTime, forKey: "endTime")
    }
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


