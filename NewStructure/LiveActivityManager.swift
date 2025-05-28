import ActivityKit
import Foundation

class LiveActivityManager {
    static let shared = LiveActivityManager()
    private var activity: Activity<SalaryCounterWidgetAttributes>?

    private init() {}

    func start(currentEarned: Double, progress: Double, startTime: Date, endTime: Date, hourlyWage: Double) {
        guard activity == nil else { return }

        let attributes = SalaryCounterWidgetAttributes()
        let contentState = SalaryCounterWidgetAttributes.ContentState(
            currentEarned: currentEarned,
            progress: progress,
            startTime: startTime,
            endTime: endTime,
            hourlyWage: hourlyWage
        )

        let content = ActivityContent(state: contentState, staleDate: nil)

        do {
            activity = try Activity.request(attributes: attributes, content: content)
            print("✅ Live Activity started")
        } catch {
            print("❌ Failed to start Live Activity: \(error)")
        }
    }

    func update(currentEarned: Double, progress: Double, startTime: Date, endTime: Date, hourlyWage: Double) {
        Task {
            guard let activity = Activity<SalaryCounterWidgetAttributes>.activities.first else { return }

            let contentState = SalaryCounterWidgetAttributes.ContentState(
                currentEarned: currentEarned,
                progress: progress,
                startTime: startTime,
                endTime: endTime,
                hourlyWage: hourlyWage
            )

            let content = ActivityContent(state: contentState, staleDate: nil)
            await activity.update(content)
            
        }
    }

    func end(currentEarned: Double, progress: Double, startTime: Date, endTime: Date, hourlyWage: Double) {
        Task {
            if let activity = activity {
                let contentState = SalaryCounterWidgetAttributes.ContentState(
                    currentEarned: currentEarned,
                    progress: progress,
                    startTime: startTime,
                    endTime: endTime,
                    hourlyWage: hourlyWage
                )
                let content = ActivityContent(state: contentState, staleDate: nil)
                await activity.end(content, dismissalPolicy: .immediate)
                self.activity = nil
                print("🛑 Live Activity ended")
            }
        }
    }
}
