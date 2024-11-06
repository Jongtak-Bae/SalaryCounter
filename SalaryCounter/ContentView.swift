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
// MARK: - Properties
struct HomeView: View {
    @AppStorage("wage") private var wage: Double = 4000 { didSet { updateHourlyWage()}}
    @AppStorage("workHoursPerDay") private var workHoursPerDay: Double = 8 { didSet { updateHourlyWage()}}
    @AppStorage("workDaysPerWeek") private var workDaysPerWeek: Double = 5{ didSet {updateHourlyWage()}}
    @AppStorage("hourlyWage") private var hourlyWage: Double = 25.0 // store hourlywage in appstorage otherwise it gets reset after force quit
    @AppStorage("currentEarned") private var currentEarned: Double = 0.0
    @AppStorage("lastResetDate") private var lastResetDate: Date?// Track when the last reset happened
    @AppStorage("isTodayOff") private var isTodayOff: Bool = false
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false
    // essional properites in widget including startTIme, endTime, showCongrations, progress
    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    //update widget if showcongratulation is changed
    @State private var showCongratulations: Bool = false { didSet { WidgetCenter.shared.reloadAllTimelines() } }
    @State private var progress: Double = 0.0
    @State private var selectedWidgetViewList: [String] = []
    @State private var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    //toggle subpage on and off
    @State private var showSettings: Bool = false
    @State private var showEdit: Bool = false
    @State private var showGuide: Bool = false
    @State private var showGallery: Bool = false
    @State private var showGuideinSetting: Bool = false
    @State private var showCustomWidgetView: Bool = false
    @StateObject var storeManager = StoreManager()// storeManager handles all in-app-purchase feature
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()//timer that fires every sec
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]// the width of each item in the grid
    //variables for handling widget background colours
    @State private var currentWidgetViewName: String = ""
    @State private var widgetColors: [String: [Color]] = ["Progress Ring": [.green, .blue], "Money Money": [.purple, .yellow], "Progress Dot" : [.orange, .pink]] // Dictionary to hold colors for each widget
    @State private var selectedColor: Color = .black
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ScrollView {
                Spacer()
                widgetListView
                Spacer()
            }
            .navigationTitle("")
            .toolbar { toolbarContent }
            .padding(.bottom)
            .sheet(isPresented: $showEdit) { editView }
            .sheet(isPresented: $showGallery) { galleryView }
            .sheet(isPresented: $showGuide) { guideView }
            .sheet(isPresented: $showCustomWidgetView) { customWidgetView }
            .sheet(isPresented: $showSettings) { settingsView }
            .onReceive(timer) { _ in updateEarnings() }
            .onAppear { initializeOnAppear() }
        }
    }
    
    // MARK: - Views
    private var widgetListView: some View {
        Group {
            if selectedWidgetViewList.count == 1 {
                addButtonView
            } else {
                LazyVGrid(columns: adaptiveColumn, spacing: 36) {
                    ForEach(selectedWidgetViewList.dropFirst(), id: \.self) { widgetViewName in
                        widgetView(for: widgetViewName)
                    }
                }
            }
        }
    }
    
    private var addButtonView: some View {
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
            .onTapGesture { showGallery = true }
            .padding()
            Spacer()
        }
    }
    
    private func widgetView(for widgetViewName: String) -> some View {
        VStack {
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: isTodayOff,
                startTime: startTime,
                endTime: endTime,
                currentEarned: currentEarned,
                progress: progress,
                showCongratulations: showCongratulations,
                widgetFace: WidgetFace(id: widgetViewName)))
            .frame(width: 158, height: 158)
            .background(LinearGradient(colors: widgetColors[widgetViewName] ?? [.black], startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(21)
            .contextMenu { removeWidgetMenu(widgetViewName: widgetViewName) }
            .onTapGesture { selectWidget(widgetViewName: widgetViewName) }
            .onAppear { widgetColors[widgetViewName] = getWidgetBackgroundinUserDefaults(widgetName: widgetViewName) }
            
            Text(NSLocalizedString(widgetViewName, comment: ""))
        }
    }
    
    private func removeWidgetMenu(widgetViewName: String) -> some View {
        Button {
            removeWidgetFromSelected(currentWidgetViewName: widgetViewName)
            updateSelectedWidgetListInUserDefaults()
        } label: {
            Label("Remove Widget", systemImage: "trash")
        }
    }
    
    private var toolbarContent: some ToolbarContent {
        Group {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(action: { showEdit = true }) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.body)
                        .foregroundColor(Color("Primary"))
                }
                Button(action: { showSettings = true }) {
                    Image(systemName: "gear")
                        .font(.body)
                        .foregroundColor(Color("Primary"))
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { showGallery = true }) {
                    Image(systemName: "plus")
                        .font(.body)
                        .foregroundColor(Color("Primary"))
                }
            }
        }
    }
    
    
    private var editView: some View {
        EditView(
            wage: $wage,
            workHoursPerDay: $workHoursPerDay,
            workDaysPerWeek: $workDaysPerWeek,
            startTime: $startTime,
            endTime: $endTime,
            hourlyWage: $hourlyWage,
            selectedWorkdays: $selectedWorkdays,
            isTodayOff: $isTodayOff
        )
    }
    
    private var galleryView: some View {
        GalleryView(
            storeManager: storeManager,
            currentEarned: $currentEarned,
            selectedWidgetViewList: $selectedWidgetViewList,
            progress: $progress,
            startTime: $startTime,
            endTime: $endTime)
    }
    
    private var guideView: some View {
        GuideView(showGuideinSetting: $showGuideinSetting)
    }
    
    private var customWidgetView: some View {
        CustomWidgetView(
            widgetName: $currentWidgetViewName,
            selectedColor: $selectedColor
        )
        .onDisappear {
            getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        }
    }
    
    private var settingsView: some View {
        SettingsView(storeManager: storeManager, showGuideinSetting: $showGuideinSetting)
    }
    

    
    // MARK: - Functions
    private func initializeOnAppear() {
        if lastResetDate == nil {
            lastResetDate = Date()
        }
        getStartAndEndTimeinUserDefaults()
        checkForMidnightReset()
        progress = calculateProgress()
        updateEarnings()
        getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
        getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        WidgetCenter.shared.reloadAllTimelines()
    }
    private func selectWidget(widgetViewName: String) {
        currentWidgetViewName = widgetViewName
        showCustomWidgetView = true
        updateSelectedColor(currentWidgetName: widgetViewName)
    }
    private func updateEarnings() {
        let earnings = EarningsCalculator.calculateCurrentEarned(
            startTime: startTime,
            endTime: endTime,
            hourlyWage: hourlyWage
        )
        currentEarned = earnings.earned
        showCongratulations = earnings.showCongratulations
    }
    
    private func updateHourlyWage() {
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    private func ShowCongratulation () -> Bool {
        let showCongratulation =  EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        return showCongratulation.showCongratulations
    }
    
    private func calculateProgress () -> Double {
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        return progress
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
        
        WidgetCenter.shared.reloadAllTimelines()//this ask widget provider to refresh the timeline to ensure data is updated
    }
    
    // Update startTime and endTime to today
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
    }
    
    private func removeWidgetFromSelected(currentWidgetViewName: String) {
        var tempList = selectedWidgetViewList
        tempList.removeAll(where: { $0 == currentWidgetViewName })
        selectedWidgetViewList = tempList
        // MARK: TODO - reset the bg to default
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
    private func getWidgetBackgroundinUserDefaults(widgetName: String) -> [Color] {
        if let colorData = UserDefaults(suiteName: "group.salarycounter")?.object(forKey: "backgroundColor_\(widgetName)") as? [CGFloat], colorData.count >= 3 {
            // Assuming colorData is a single color, adjust this logic if using multiple colors
            //print("Custom colors found for \(entry.widgetFace.id): \(colorData)") // Debugging: show custom colors
            return [Color(UIColor(red: colorData[0], green: colorData[1], blue: colorData[2], alpha: 1))]
        } else {
            let defaultColors = WidgetBackground.defaultColorsForWidgetFace(widgetName)
            
            return defaultColors
        }
    }
    private func getCurrentWidgetBackground(currentWidgetName: String) {
        widgetColors[currentWidgetName] = [selectedColor,selectedColor]
        
    }
    private func updateSelectedColor(currentWidgetName: String) {
        selectedColor = widgetColors[currentWidgetName]?.first ?? .orange
    }
    
}
