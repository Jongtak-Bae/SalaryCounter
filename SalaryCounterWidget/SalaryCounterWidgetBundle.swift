//
//  SalaryCounterWidgetBundle.swift
//  SalaryCounterWidget
//
//  Created by Jeong on 2024-07-29.
//

import WidgetKit
import SwiftUI

@main
struct SalaryCounterWidgetBundle: WidgetBundle {
    var body: some Widget {
        SalaryCounterWidget()
        LockScreenWidget()
        // SalaryCounterWidgetLiveActivity()  // Commented out - not configured
    }
}
