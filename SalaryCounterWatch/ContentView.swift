import SwiftUI

import WatchConnectivity
struct ContentView: View {
    @State var isOff: Bool = false
    @State var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @State var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    @State private var currentEarned: Double = 0.0
    @State private var progress: Double = 0.0
    @State var showCongratulations: Bool = false
    @State private var selectedWidgetViewList: [String] = []
    @State private var hourlyWage: Double = 0.0
    @State var selectedWorkdays: Set<DayOfWeek> = [.thursday]
    
    var body: some View {
        ScrollView {
            Button("Get userdefault"){
                updateUserDefaults()
                getDatafromUserDefaults()
               
            }
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(date: Date(), isOff: isOff, startTime: startTime, endTime: endTime, currentEarned: currentEarned, progress: progress, showCongratulations: showCongratulations, widgetFace: WidgetFace(id: "Progress Bar")))
        }
        .onAppear {
            getDatafromUserDefaults()
            // Add observer for UserDefaults changes
            NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { _ in
                handleUserDefaultsChange()
            }
        }
        .onDisappear {
            // Remove observer when view disappears to avoid memory leaks
            NotificationCenter.default.removeObserver(self, name: UserDefaults.didChangeNotification, object: nil)
        }
    }
    private func updateUserDefaults(){
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(10 * 3600)
        defaults?.set(startTime, forKey: "startTime")
    }
 
    private func getDatafromUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        hourlyWage = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        // Get selectedWorkdays from UserDefaults
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            // Convert [String] back to Set<DayOfWeek>
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        } else {
            print("selectedWorkdays are not found")
        }
       
        // Calculate earnings and other values
        updateCalculatedValues()
    }
    
    private func updateCalculatedValues() {
        currentEarned = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage).earned
        showCongratulations = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage).showCongratulations
        progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
    }
    
    // Handle changes in UserDefaults
    private func handleUserDefaultsChange() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        
        // Check if selectedWorkdays has changed
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            print(savedWorkdays)
            let updatedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
            if updatedWorkdays != selectedWorkdays {
                selectedWorkdays = updatedWorkdays
                print("selectedWorkdays changed: \(selectedWorkdays)")
                updateCalculatedValues() // Update the UI and data based on new workdays
            }
        }
        
        // You can add similar checks for other keys like startTime, endTime, hourlyWage if needed
    }
    
    // Function to check if today is a workday
    func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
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
}


class ExtensionDelegate: NSObject, WKExtensionDelegate, WCSessionDelegate {
    
    func applicationDidFinishLaunching() {
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }

    // MARK: - WCSessionDelegate Methods
    
    // This method is called when the session activation completes
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WCSession activation failed with error: \(error.localizedDescription)")
        } else {
            print("WCSession activated with state: \(activationState.rawValue)")
        }
    }

    // This method handles received messages
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        // Handle the message received from iOS app
        if let workdays = message["selectedWorkdays"] as? [String] {
            let defaults = UserDefaults(suiteName: "group.salarycounter")
            defaults?.set(workdays, forKey: "selectedWorkdays")
            defaults?.synchronize()
        }
    }

    // For handling message data, you can also implement these optional methods:
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        // Handle messages that require a reply
        replyHandler(["response": "Received!"])
    }
}
