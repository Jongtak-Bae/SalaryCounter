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
// MARK: - HomeView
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
    @AppStorage("lastResetDate") private var lastResetDate: Date?// Track when the last reset happened
    
    // essional properites in widget including startTIme, endTime, showCongrations, progress
    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600) {
        didSet {
            saveStartAndEndTimeToUsersDefaults()// if startTime changed by user, update it in userdefaults
          }
    }
    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600){
        didSet {
            saveStartAndEndTimeToUsersDefaults()// if endTime changed by user, update it in userdefaults
          }
    }
        
    @State private var showCongratulations: Bool = false {
        didSet {
            //update widget if showcongratulation is changed
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    @State private var progress: Double = 0.0
    //the widget user pick from gallery
    @State private var selectedWidgetViewList: [String] = []
    //toggle subpage on and off
    @State private var showSettings: Bool = false
    @State private var showEdit: Bool = false
    @State private var showGuide: Bool = false
    @State private var showGallery: Bool = false
    @State private var showGuideinSetting: Bool = false
    // storeManager handles all in-app-purchase feature
    @StateObject var storeManager = StoreManager()


    //timer that fires every sec
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    // the width of each item in the grid
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]
    
   
    
   
    
  // MARK: - Body
    var body: some View {
        NavigationStack {
            ScrollView {
        
                Spacer()
                if selectedWidgetViewList.count == 1 { // show a puls icon when no widget is selected by user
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
                                
                                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                                    date: Date(),
                                    startTime: startTime,
                                    endTime: endTime,
                                    currentEarned: currentEarned,
                                    progress: progress,
                                    showCongratulations: showCongratulations,
                                    widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName)), id: UUID(), name: widgetViewName)
                                    .frame(width: 158, height: 158)
                                    .background(WidgetBackground(entry: SalaryCounterWidgetEntry(
                                        date: Date(),
                                        startTime: startTime,
                                        endTime: endTime,
                                        currentEarned: 120.00,
                                        progress: progress,
                                        showCongratulations: false,
                                        widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName))))
                                    .cornerRadius(21)
//                                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
//                                    .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 4)
                                
                                
                                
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
           checkForMidnightReset()
           
           updateEarnings()
        progress = calculateProgress()
        }
        .onAppear(){
            if lastResetDate == nil {
                               // First launch, set the current date as lastResetDate
                               lastResetDate = Date()
                           }
            getStartAndEndTimeinUserDefaults()
            checkForMidnightReset()
            progress = calculateProgress()
            updateEarnings()
            getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
            
            WidgetCenter.shared.reloadAllTimelines()
            
            
           
           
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
            GalleryView(storeManager: storeManager, currentEarned: $currentEarned, selectedWidgetViewList: $selectedWidgetViewList, progress: $progress, startTime: $startTime, endTime: $endTime)
        }
        .sheet(isPresented: $showGuide) {
            GuideView(showGuideinSetting: $showGuideinSetting)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(storeManager: storeManager, showGuideinSetting: $showGuideinSetting)
        }
       
    }
    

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
        let calendar = Calendar.current
        if !calendar.isDate(now, inSameDayAs: lastResetDate ?? Date()) {
            resetEarnings()
       }
    }
    
    
    private func resetEarnings() {
      
        updateStartAndEndTimesForToday()
        // Reset the earnings and related state
        currentEarned = 0.0
        showCongratulations = false
        progress = 0.0
        lastResetDate = Date()
        
        WidgetCenter.shared.reloadAllTimelines()
    }

    
    // Update startTime and endTime for the current day
      private func updateStartAndEndTimesForToday() {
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

          // Save to UserDefaults
          saveStartAndEndTimeToUsersDefaults()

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





