//
//  SalaryCounterApp.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-07-24.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}

@main
struct SalaryCounterApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                                    // Ensure user is authenticated anonymously on app launch
                                    signInAnonymously()
                                }
                .onOpenURL{url in
                    print(url)
                    
                }
              
                }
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

