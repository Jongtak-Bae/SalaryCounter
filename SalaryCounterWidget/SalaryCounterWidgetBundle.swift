//
//  SalaryCounterWidgetBundle.swift
//  SalaryCounterWidget
//
//  Created by Jeong on 2024-09-26.
//

import WidgetKit
import SwiftUI


struct SalaryCounterWidgetBundle: WidgetBundle {
    var body: some Widget {
        #if os(iOS)
        SalaryCounterWidget()
        #endif
        LockScreenWidget()
    }
}
