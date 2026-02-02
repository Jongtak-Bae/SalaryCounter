//
//  AppIcon.swift
//  SalaryCounter
//
//  Created for custom app icon feature
//

import Foundation

enum AppIcon: String, CaseIterable, Identifiable, Hashable {
    case `default` = "Default"
    case icon1 = "Icon1"
    case icon2 = "Icon2"
    case icon3 = "Icon3"
    case icon4 = "Icon4"
    case icon5 = "Icon5"
    case icon6 = "Icon6"
    case icon7 = "Icon7"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .default:
            return NSLocalizedString("Default", comment: "Default app icon")
        case .icon1:
            return NSLocalizedString("Icon 1", comment: "App icon variant 1")
        case .icon2:
            return NSLocalizedString("Icon 2", comment: "App icon variant 2")
        case .icon3:
            return NSLocalizedString("Icon 3", comment: "App icon variant 3")
        case .icon4:
            return NSLocalizedString("Icon 4", comment: "App icon variant 4")
        case .icon5:
            return NSLocalizedString("Icon 5", comment: "App icon variant 5")
        case .icon6:
            return NSLocalizedString("Icon 6", comment: "App icon variant 6")
        case .icon7:
            return NSLocalizedString("Icon 7", comment: "App icon variant 7")
        }
    }

    var symbolImageName: String {
        switch self {
        case .default:
            return "$"
        case .icon1:
            return "¥"
        case .icon2:
            return "€"
        case .icon3:
            return "£"
        case .icon4:
            return "♠︎"
        case .icon5:
            return "♣︎"
        case .icon6:
            return "♥︎"
        case .icon7:
            return "♦︎"
        }
    }

    var previewImageName: String {
        switch self {
        case .default:
            return "motivcount-appicon1"
        case .icon1:
            return "motivcount-appicon2"
        case .icon2:
            return "motivcount-appicon3"
        case .icon3:
            return "motivcount-appicon4"
        case .icon4:
            return "motivcount-appicon5"
        case .icon5:
            return "motivcount-appicon6"
        case .icon6:
            return "motivcount-appicon7"
        case .icon7:
            return "motivcount-appicon8"
        }
    }

    // Alternate icon name for UIApplication.setAlternateIconName
    // nil means use primary icon
    var alternateIconName: String? {
        switch self {
        case .default:
            return nil
        case .icon1:
            return "AppIcon1"
        case .icon2:
            return "AppIcon2"
        case .icon3:
            return "AppIcon3"
        case .icon4:
            return "AppIcon4"
        case .icon5:
            return "AppIcon5"
        case .icon6:
            return "AppIcon6"
        case .icon7:
            return "AppIcon7"
        }
    }

    // Only default icon is free, all others require premium
    var requiresPremium: Bool {
        return self != .default
    }
}
