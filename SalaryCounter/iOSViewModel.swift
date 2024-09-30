//
//  iOSViewModel.swift
//  MotivCount
//
//  Created by Jeong on 2024-09-27.
//

import SwiftUI
import Combine
import WatchConnectivity

class iOSViewModel: NSObject, ObservableObject, WCSessionDelegate {
    //required functions to conform WCSessionDelegate protocal
    func sessionDidBecomeInactive(_ session: WCSession) {
        print("sessionDidBecomeInactive")
    }
    func sessionDidDeactivate(_ session: WCSession) {
        print("sessionDidDeactivate")
    }
    
    
    
    @Published var startTime: Date = Date()
    @Published var endTime: Date = Date()
    @Published var hourlyWage: Double = 0.0
    @Published var selectedWorkdays: [String] = []
    @Published var selectedWidgetViewList: [String] = []
    
    private var userDefaultsObserver: AnyCancellable?// for observering userdefaults changes

    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
        loadDataFromUserDefaults()
        observeUserDefaultsChanges()
    }
    
  
    
    // Fetch the data from UserDefaults
    func loadDataFromUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        if let savedStartTime = defaults?.object(forKey: "startTime") as? Date {
            self.startTime = savedStartTime
        }
        if let savedEndTime = defaults?.object(forKey: "endTime") as? Date {
            self.endTime = savedEndTime
        }
        if let savedHourlyWage = defaults?.double(forKey: "hourlyWage") as? Double {
            self.hourlyWage = savedHourlyWage
        }
        if let savedSelectedWidgetViewList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] {
            self.selectedWidgetViewList = savedSelectedWidgetViewList
        }else{
            print("can not found selectedWidgetViewList")
        }
        // Load saved workdays
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = savedWorkdays
           
        }
        
        

        // Send the updated data to the watch
        sendDataToWatch()
    }

    // Observe changes in UserDefaults
    func observeUserDefaultsChanges() {
        userDefaultsObserver = NotificationCenter.default
            .publisher(for: UserDefaults.didChangeNotification)
            .sink { [weak self] _ in
                // Reload data when UserDefaults changes
                self?.loadDataFromUserDefaults()
            }
    }

    // Send data to Apple Watch
    func sendDataToWatch() {
        if WCSession.default.isReachable {
            let data: [String: Any] = [
                "startTime": self.startTime,
                "endTime": self.endTime,
                "hourlyWage": self.hourlyWage,
                "selectedWidgetViewList": self.selectedWidgetViewList,
                "selectedWorkdays": self.selectedWorkdays
                
            ]
            WCSession.default.sendMessage(data, replyHandler: nil) { error in
                print("Error sending message: \(error.localizedDescription)")
            }
        } else {
            print("Watch is not reachable")
        }
    }

    // WCSessionDelegate method
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("iOS session activated")
    }

    deinit {
        userDefaultsObserver?.cancel()
    }

}

