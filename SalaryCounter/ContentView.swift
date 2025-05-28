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
    //Users Input Data
    @State private var wage: Double = 4000
    @State private var selectedSalaryType: SalaryType = .monthly
    @State private var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @State private var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    @State private var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    
    
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()//timer that fires every sec
    
    @State private var selectedWidgetViewList: [String] = []
  
    
    //toggle subpage on and off
    @State private var showSettings: Bool = false
    @State private var showEdit: Bool = false
    @State private var showGuide: Bool = false
    @State private var showGallery: Bool = false
    @State private var showGuideinSetting: Bool = false
    @State private var showCustomWidgetView: Bool = false
    @StateObject var storeManager = StoreManager()// storeManager handles all in-app-purchase feature
    
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]// the width of each item in the grid
    //variables for handling widget background colours
    @State private var currentWidgetViewName: String = ""
    @State private var widgetColors: [String: [Color]] = ["Progress Ring": [.green, .blue], "Money Money": [.purple, .yellow], "Progress Dot" : [.orange, .pink]] // Dictionary to hold colors for each widget
    @State private var selectedColor: Color = .black
    
    @State private var isShowingCustomizer = false
    let allStyles: [WidgetStyle] = [
        WidgetStyle(_id: "style1", name: "Classic", supportsBackground: true, supportsFont: true, supportsProgressShape: true),
        WidgetStyle(_id: "style2", name: "Minimal", supportsBackground: false, supportsFont: true, supportsProgressShape: false),
        WidgetStyle(_id: "style3", name: "Ringed", supportsBackground: true, supportsFont: false, supportsProgressShape: true),
    ]
    //@StateObject private var viewModel: WidgetCustomizerViewModel
    

    @StateObject private var earningModel = EarningModel()

    
    
   
     
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ScrollView {
//                Button{
//                    LiveActivityManager.shared.start(currentEarned: earningModel.currentEarned, progress: earningModel.progress, startTime: startTime, endTime: endTime, hourlyWage: earningModel.hourlyWage)
//                }label: {
//                    Text("start Live Activity")
//                }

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
            .onReceive(timer) { _ in earningModel.updateEarnings() }
            .onAppear {
                
                earningModel.resetDailyLiveActivityFlagIfNeeded()
                earningModel.evaluateLiveActivityState()

                initializeOnAppear()
                
            }
            //            .sheet(isPresented: $isShowingCustomizer) {
            //                WidgetCustomizerView(viewModel: viewModel, allStyles: allStyles, currentCenterID: $viewModel.selectedStyleID)
            //            }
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
                isOff: earningModel.isOff,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: earningModel.showCongratulations,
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
            selectedSalaryType: $selectedSalaryType,
            selectedWorkdays: $selectedWorkdays,
            startTime: $startTime,
            endTime: $endTime,
            earningModel: earningModel
        )
    }
    
    private var galleryView: some View {
        GalleryView(
            storeManager: storeManager,
            earningModel: earningModel,
            selectedWidgetViewList: $selectedWidgetViewList,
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
//        if lastResetDate == nil {
//            lastResetDate = Date()
//        }
       // getStartAndEndTimeinUserDefaults()
        //checkForMidnightReset()
        //progress = calculateProgress()
        //updateEarnings()
        getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
        getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        WidgetCenter.shared.reloadAllTimelines()
    }
    private func selectWidget(widgetViewName: String) {
        currentWidgetViewName = widgetViewName
        showCustomWidgetView = true
        updateSelectedColor(currentWidgetName: widgetViewName)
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
    
//    private func getUserInputsFromUserDefaults(){
//        let defaults = UserDefaults(suiteName: "group.salarycounter")
//        wage = defaults?.object(forKey: "wage") as? Double ?? 4000
//        startTime = defaults?.object(forKey: "startTime") as? Date ?? Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
//        endTime = defaults?.object(forKey: "endTime") as? Date ?? Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
//        selectedSalaryType = defaults?.object(forKey: "selectedSalaryType") as? SalaryType ?? .monthly
//        selectedWorkdays = defaults?.object(forKey: "selectedWorkdays") as? Set<DayOfWeek> ?? [.monday, .tuesday, .wednesday, .thursday, .friday]
//        
//        
//    }
    
}

