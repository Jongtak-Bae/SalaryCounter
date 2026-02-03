//
//  SalaryCounterWidgetLiveActivity.swift
//  SalaryCounterWidget
//
//  Created by Jeong on 2024-07-29.
//

import ActivityKit
import WidgetKit
import SwiftUI

// Note: SalaryCounterWidgetAttributes is now defined in LiveActivityAttributes.swift
// which is shared between the main app and widget extension targets

struct SalaryCounterWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SalaryCounterWidgetAttributes.self) { context in
            // Lock screen/banner UI
            LiveActivityLockScreenView(
                context: context,
                currentTime: Date()
            )
            .activityBackgroundTint(Color.black.opacity(0.3))
            .activitySystemActionForegroundColor(Color.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    let _ = context.state.manualRefreshCount
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Earned")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(formatCurrency(
                            EarningsCalculator.calculateCurrentEarned(
                                startTime: context.attributes.workdayStartTime,
                                endTime: context.attributes.workdayEndTime,
                                hourlyWage: context.attributes.hourlyWage,
                                currentTime: Date()
                            ).earned,
                            currencySymbol: context.attributes.currencySymbol
                        ))
                        .font(.title3.bold())
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    let _ = context.state.manualRefreshCount
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Progress")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("\(Int(ProgressCalculator.calculateProgress(startTime: context.attributes.workdayStartTime, endTime: context.attributes.workdayEndTime, currentTime: Date()) * 100))%")
                            .font(.title3.bold())
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    let _ = context.state.manualRefreshCount
                    let progress = ProgressCalculator.calculateProgress(
                        startTime: context.attributes.workdayStartTime,
                        endTime: context.attributes.workdayEndTime,
                        currentTime: Date()
                    )
                    VStack(spacing: 8) {
                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .tint(.green)

                        HStack {
                            Text(formatTime(context.attributes.workdayStartTime))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(formatTime(context.attributes.workdayEndTime))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)
                }
            } compactLeading: {
                let _ = context.state.manualRefreshCount
                HStack(spacing: 2) {
                    Text(context.attributes.currencySymbol)
                        .font(.caption.bold())
                    Text(formatEarningsCompact(
                        EarningsCalculator.calculateCurrentEarned(
                            startTime: context.attributes.workdayStartTime,
                            endTime: context.attributes.workdayEndTime,
                            hourlyWage: context.attributes.hourlyWage,
                            currentTime: Date()
                        ).earned
                    ))
                    .font(.caption.bold())
                }
            } compactTrailing: {
                let _ = context.state.manualRefreshCount
                Text("\(Int(ProgressCalculator.calculateProgress(startTime: context.attributes.workdayStartTime, endTime: context.attributes.workdayEndTime, currentTime: Date()) * 100))%")
                    .font(.caption.bold())
            } minimal: {
                let _ = context.state.manualRefreshCount
                Text(formatEarningsCompact(
                    EarningsCalculator.calculateCurrentEarned(
                        startTime: context.attributes.workdayStartTime,
                        endTime: context.attributes.workdayEndTime,
                        hourlyWage: context.attributes.hourlyWage,
                        currentTime: Date()
                    ).earned
                ))
                .font(.caption2.bold())
            }
            .keylineTint(Color.green)
        }
    }
}

// MARK: - Lock Screen View
struct LiveActivityLockScreenView: View {
    let context: ActivityViewContext<SalaryCounterWidgetAttributes>
    let currentTime: Date

    var body: some View {
        // Use state to ensure view updates when state changes
        let _ = context.state.manualRefreshCount
        let now = Date()

        let earnings = EarningsCalculator.calculateCurrentEarned(
            startTime: context.attributes.workdayStartTime,
            endTime: context.attributes.workdayEndTime,
            hourlyWage: context.attributes.hourlyWage,
            currentTime: now
        )
        let progress = ProgressCalculator.calculateProgress(
            startTime: context.attributes.workdayStartTime,
            endTime: context.attributes.workdayEndTime,
            currentTime: now
        )

        VStack(spacing: 12) {
            if currentTime < context.attributes.workdayStartTime {
                // Pre-work state
                VStack(spacing: 8) {
                    Text("Work starts soon")
                        .font(.headline)
                    Text(timeUntilStart(from: currentTime, start: context.attributes.workdayStartTime))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            } else if currentTime >= context.attributes.workdayEndTime {
                // Post-work state
                VStack(spacing: 8) {
                    Text("Day Complete!")
                        .font(.headline)
                    Text(formatCurrency(earnings.earned, currencySymbol: context.attributes.currencySymbol))
                        .font(.title.bold())
                }
            } else {
                // During work state
                VStack(spacing: 8) {
                    Text("Current Earnings")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(formatCurrency(earnings.earned, currencySymbol: context.attributes.currencySymbol))
                        .font(.title.bold())

                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .tint(.green)
                        .frame(maxWidth: .infinity)

                    HStack {
                        Text(formatTime(context.attributes.workdayStartTime))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(progress * 100))%")
                            .font(.caption.bold())
                        Spacer()
                        Text(formatTime(context.attributes.workdayEndTime))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
    }
}

// MARK: - Helper Functions
private func formatCurrency(_ amount: Double, currencySymbol: String) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.minimumFractionDigits = 2
    formatter.maximumFractionDigits = 2
    let formattedAmount = formatter.string(from: NSNumber(value: amount)) ?? "0.00"
    return "\(currencySymbol)\(formattedAmount)"
}

private func formatEarningsCompact(_ amount: Double) -> String {
    if amount >= 1000 {
        return String(format: "%.1fK", amount / 1000)
    } else {
        return String(format: "%.0f", amount)
    }
}

private func formatTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
}

private func timeUntilStart(from current: Date, start: Date) -> String {
    let interval = start.timeIntervalSince(current)
    let hours = Int(interval) / 3600
    let minutes = (Int(interval) % 3600) / 60

    if hours > 0 {
        return "in \(hours)h \(minutes)m"
    } else {
        return "in \(minutes)m"
    }
}

// MARK: - Previews
struct SalaryCounterWidgetLiveActivity_Previews: PreviewProvider {
    static let attributes = SalaryCounterWidgetAttributes(
        workdayStartTime: Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600),
        workdayEndTime: Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600),
        hourlyWage: 50.0,
        workdayName: "Mon",
        currencySymbol: "$"
    )
    static let contentState = SalaryCounterWidgetAttributes.ContentState(
        lastUpdateTime: Date(),
        manualRefreshCount: 0
    )

    static var previews: some View {
        attributes
            .previewContext(contentState, viewKind: .dynamicIsland(.compact))
            .previewDisplayName("Island Compact")
        attributes
            .previewContext(contentState, viewKind: .dynamicIsland(.expanded))
            .previewDisplayName("Island Expanded")
        attributes
            .previewContext(contentState, viewKind: .dynamicIsland(.minimal))
            .previewDisplayName("Minimal")
        attributes
            .previewContext(contentState, viewKind: .content)
            .previewDisplayName("Notification")
    }
}
