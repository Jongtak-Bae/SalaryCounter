//
//  AppIconManager.swift
//  SalaryCounter
//
//  Created for custom app icon feature
//

import UIKit
import SwiftUI

enum AppIconError: Error {
    case premiumRequired
    case changeNotSupported
    case changeFailed(Error)
}

class AppIconManager: ObservableObject {
    @Published var currentIcon: AppIcon

    static let shared = AppIconManager()

    private init() {
        // Load saved icon from UserDefaults
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let savedIconRawValue = defaults?.string(forKey: "selectedAppIcon") ?? "Default"
        self.currentIcon = AppIcon(rawValue: savedIconRawValue) ?? .default
    }

    /// Set the app icon with premium access check
    func setIcon(_ icon: AppIcon, hasPremiumAccess: Bool, completion: @escaping (Result<Void, AppIconError>) -> Void) {
        // Check premium requirement
        if icon.requiresPremium && !hasPremiumAccess {
            completion(.failure(.premiumRequired))
            return
        }

        // Check if alternate icons are supported
        guard UIApplication.shared.supportsAlternateIcons else {
            completion(.failure(.changeNotSupported))
            return
        }

        // Set the icon
        let iconName = icon.alternateIconName
        print("Setting alternate icon to: \(iconName ?? "nil (default)")")
        UIApplication.shared.setAlternateIconName(iconName) { error in
            if let error = error {
                completion(.failure(.changeFailed(error)))
            } else {
                // Save selection to UserDefaults
                let defaults = UserDefaults(suiteName: "group.salarycounter")
                defaults?.set(icon.rawValue, forKey: "selectedAppIcon")

                // Update published property on main thread
                DispatchQueue.main.async {
                    self.currentIcon = icon
                }

                completion(.success(()))
            }
        }
    }

    /// Get current app icon from system
    func getCurrentIconFromSystem() -> AppIcon {
        if let currentAlternateName = UIApplication.shared.alternateIconName {
            // Find matching icon by alternateIconName
            return AppIcon.allCases.first(where: { $0.alternateIconName == currentAlternateName }) ?? .default
        } else {
            // No alternate icon set, using default
            return .default
        }
    }
}
