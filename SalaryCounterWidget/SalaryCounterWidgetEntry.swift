import WidgetKit
import SwiftUI

struct SalaryCounterWidgetEntry: TimelineEntry {
    let date: Date
    let isPremium: Bool
    let isOff: Bool
    let startTime: Date
    let endTime: Date
    let currentEarned: Double
    let progress: Double
    let showCongratulations: Bool
    let widgetFace: WidgetFace
    let forceDefaultTheme: Bool
}
