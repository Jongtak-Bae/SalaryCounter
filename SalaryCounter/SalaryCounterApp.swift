//
//  SalaryCounterApp.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-07-24.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
// import BackgroundTasks  // Live Activity - Commented out

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()

        // Live Activity background task - Commented out
        // BGTaskScheduler.shared.register(
        //     forTaskWithIdentifier: "com.salarycounter.refresh",
        //     using: nil
        // ) { task in
        //     self.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        // }

        return true
    }

    // Live Activity background methods - Commented out
    // func applicationDidEnterBackground(_ application: UIApplication) {
    //     scheduleBackgroundRefresh()
    // }
    //
    // private func scheduleBackgroundRefresh() {
    //     let request = BGAppRefreshTaskRequest(identifier: "com.salarycounter.refresh")
    //     request.earliestBeginDate = Calendar.current.date(
    //         byAdding: .hour,
    //         value: 4,
    //         to: Date()
    //     )
    //     try? BGTaskScheduler.shared.submit(request)
    // }
    //
    // private func handleBackgroundRefresh(task: BGAppRefreshTask) {
    //     scheduleBackgroundRefresh()
    //     task.setTaskCompleted(success: true)
    // }
}

@main
struct SalaryCounterApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    // @Environment(\.scenePhase) private var scenePhase  // Live Activity - Commented out
    // @StateObject private var timerManager = LiveActivityTimerManager()  // Live Activity - Commented out

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Ensure user is authenticated anonymously on app launch
                    signInAnonymously()
                }
                .onOpenURL { url in
                    print(url)
                }
        }
        // Live Activity timer - Commented out
        // .onChange(of: scenePhase) { oldPhase, newPhase in
        //     switch newPhase {
        //     case .active:
        //         timerManager.startTimer()
        //     case .background, .inactive:
        //         timerManager.stopTimer()
        //     @unknown default:
        //         break
        //     }
        // }
    }

    // Function to handle anonymous sign-in
    func signInAnonymously() {
        Auth.auth().signInAnonymously() { authResult, error in
            if let error = error {
                print("Error signing in anonymously: \(error.localizedDescription)")
            } else {
                print("Signed in anonymously with UID: \(authResult?.user.uid ?? "Unknown")")
            }
        }
    }
}

// Live Activity timer manager - Commented out
// @MainActor
// class LiveActivityTimerManager: ObservableObject {
//     private var timer: Timer?
//
//     func startTimer() {
//         stopTimer()
//         Task {
//             await LiveActivityManager.shared.updateLiveActivity()
//         }
//         timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
//             Task {
//                 await LiveActivityManager.shared.updateLiveActivity()
//             }
//         }
//     }
//
//     func stopTimer() {
//         timer?.invalidate()
//         timer = nil
//     }
// }

