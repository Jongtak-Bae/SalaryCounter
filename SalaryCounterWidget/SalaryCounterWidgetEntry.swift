import WidgetKit
import SwiftUI

struct SalaryCounterWidgetEntry: TimelineEntry {
    let date: Date
    let startTime: Date
    let endTime: Date
    let currentEarned: Double
    let progress: Double
    let showCongratulations: Bool
    let widgetTypes: WidgetType
}
