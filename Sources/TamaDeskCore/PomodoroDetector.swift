import Foundation

public struct PomodoroDetector {
    private var activityTimestamps: [Date] = []
    private var lastPomodoroDetectedAt: Date? = nil
    private let requiredActivityMinutes: TimeInterval = 25
    private let requiredBreakMinutes: TimeInterval = 5
    private let maxIdleGapSeconds: TimeInterval = 120 // 2 min gap allowed during "active"

    public init() {}

    public mutating func recordActivity(at time: Date) {
        activityTimestamps.append(time)
        // Keep only last 60 min of timestamps
        let cutoff = time.addingTimeInterval(-3600)
        activityTimestamps.removeAll { $0 < cutoff }
    }

    public mutating func checkForPomodoro(idleSince: Date, now: Date) -> Bool {
        let breakDuration = now.timeIntervalSince(idleSince)
        guard breakDuration >= requiredBreakMinutes * 60 else { return false }

        let activityBefore = activityTimestamps.filter { $0 <= idleSince }
        guard !activityBefore.isEmpty else { return false }

        let sorted = activityBefore.sorted()
        var activeSeconds: TimeInterval = 0
        for i in 1..<sorted.count {
            let gap = sorted[i].timeIntervalSince(sorted[i - 1])
            if gap <= maxIdleGapSeconds {
                activeSeconds += gap
            }
        }
        // Include trailing time from last activity to idle start
        if let last = sorted.last {
            let trailing = idleSince.timeIntervalSince(last)
            if trailing <= maxIdleGapSeconds {
                activeSeconds += trailing
            }
        }

        guard activeSeconds >= requiredActivityMinutes * 60 else { return false }

        // Prevent double detection
        if let last = lastPomodoroDetectedAt, idleSince.timeIntervalSince(last) < 60 {
            return false
        }

        lastPomodoroDetectedAt = idleSince
        activityTimestamps.removeAll()
        return true
    }
}
