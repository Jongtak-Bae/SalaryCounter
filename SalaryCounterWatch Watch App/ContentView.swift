import SwiftUI

import WatchConnectivity
struct ContentView: View {
    @StateObject var viewModel = WatchViewModel()
    //properties for widget view
    @State var isOff: Bool = false
    @State var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @State var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    @State private var hourlyWage: Double = 0.0
    @State private var currentEarned: Double = 0.0
    @State private var progress: Double = 0.0
    @State var showCongratulations: Bool = false
    
    @State private var selectedWidgetViewList: [String] = []
    @State var selectedWorkdays: Set<DayOfWeek> = []
    
    @State var lastResetDate: Date?
    //timer that fires every sec
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ScrollView{
            
            if selectedWidgetViewList.isEmpty || selectedWidgetViewList.count == 1 {
                VStack{
                    Text("Open MotivCount on your iphone and add a widget")
                        .foregroundStyle(.white.opacity(0.6))
                        .padding()
                        .multilineTextAlignment(.center)
                }
                .frame(width: 158, height: 158)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(21)
               
                
            }else {
                ForEach(viewModel.selectedWidgetViewList.dropFirst(), id: \.self) { widgetViewName in
                    VStack{
                        SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                            date: Date(),
                            isOff: isOff,
                            startTime: startTime,
                            endTime: endTime,
                            currentEarned: currentEarned,
                            progress: progress,
                            showCongratulations: showCongratulations,
                            widgetFace: WidgetFace(id: widgetViewName))
                        )
                        .frame(width: 158, height: 158)
                        .background(WidgetBackground(entry: SalaryCounterWidgetEntry(
                            date: Date(),
                            isOff: false,
                            startTime: startTime,
                            endTime: endTime,
                            currentEarned: currentEarned,
                            progress: progress,
                            showCongratulations: showCongratulations,
                            widgetFace: WidgetFace(id: widgetViewName))))
                        .cornerRadius(21)
                    }
                 
                }
            }
            
        }
        
        .onReceive(timer) { _ in
            //update currentEarned and progress every sec
            calculateCurrentEarned()
            calculateProgress()
            isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
            checkForMidnightReset()
        }
        .onAppear() {
            calculateCurrentEarned()
            calculateProgress()
            isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
            checkForMidnightReset()
            
        }
        .onChange(of: viewModel.selectedWorkdays) {
            selectedWorkdays = viewModel.selectedWorkdays
        }
        .onChange(of: viewModel.startTime) {
            startTime = viewModel.startTime
        }
        .onChange(of: viewModel.endTime) {
            endTime = viewModel.endTime
        }
        .onChange(of: viewModel.selectedWidgetViewList) {
            selectedWidgetViewList = viewModel.selectedWidgetViewList
        }
        
        
    }
    // MARK: - Functions
    private func calculateCurrentEarned() {
        currentEarned =  EarningsCalculator.calculateCurrentEarned(
            startTime: viewModel.startTime,
            endTime: viewModel.endTime,
            hourlyWage: viewModel.hourlyWage).earned
        showCongratulations = EarningsCalculator.calculateCurrentEarned(
            startTime: viewModel.startTime,
            endTime: viewModel.endTime,
            hourlyWage: viewModel.hourlyWage).showCongratulations
    }
    private func calculateProgress () {
        progress = ProgressCalculator.calculateProgress(startTime: viewModel.startTime, endTime: viewModel.endTime)
    }
    
    // Function to check if today is a workday
    private func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
        let today = getTodayDayOfWeek()
        return selectedWorkdays.contains(today)
    }
    
    // Function to get today's day of the week as DayOfWeek enum
    private func getTodayDayOfWeek() -> DayOfWeek {
        let calendar = Calendar.current
        let weekdayIndex = calendar.component(.weekday, from: Date())
        
        // Convert weekday index to DayOfWeek enum (Sunday is 1 in Calendar)
        switch weekdayIndex {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday // Default case
        }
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
    }
    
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

    }
    
}







