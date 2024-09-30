//
//  WatchViewModel.swift
//  SalaryCounterWatch Watch App
//
//  Created by Jeong on 2024-09-28.
//

import SwiftUI
import WatchConnectivity

class WatchViewModel: NSObject, ObservableObject, WCSessionDelegate {
    @Published var startTime: Date = Date()
    @Published var endTime: Date = Date()
    @Published var hourlyWage: Double = 0.0
    @Published var selectedWidgetViewList: [String] = []
    @Published var selectedWorkdays: Set<DayOfWeek> = []
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }

    // Receive data from iOS
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            if let startTime = message["startTime"] as? Date {
                self.startTime = startTime
            }
            if let endTime = message["endTime"] as? Date {
                self.endTime = endTime
            }
            if let hourlyWage = message["hourlyWage"] as? Double {
                self.hourlyWage = hourlyWage
            }
            
            if let selectedWidgetViewList = message["selectedWidgetViewList"] as? [String] {
                self.selectedWidgetViewList = selectedWidgetViewList
            }
            
            if let selectedWorkdays = message["selectedWorkdays"] as? [String] {
                self.selectedWorkdays = Set(selectedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
            }else{
                print("no selected work day found")
            }
            
            
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Watch session activated")
    }
}

