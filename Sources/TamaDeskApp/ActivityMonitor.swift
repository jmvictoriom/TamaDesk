import AppKit
import CoreGraphics
import TamaDeskCore

protocol ActivityMonitorDelegate: AnyObject {
    func activityMonitor(_ monitor: ActivityMonitor, idleStateChanged isIdle: Bool)
    func activityMonitor(_ monitor: ActivityMonitor, frontAppChanged appName: String)
    func activityMonitor(_ monitor: ActivityMonitor, pomodoroDetected: Bool)
    func activityMonitor(_ monitor: ActivityMonitor, breakDetected: Bool)
}

class ActivityMonitor: NSObject {
    weak var delegate: ActivityMonitorDelegate?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var idleTimer: Timer?
    private var trackingTimer: Timer?
    private var pomodoroDetector = PomodoroDetector()

    private(set) var isIdle: Bool = false
    private var lastActivityTime: Date = Date()
    private var idleThreshold: TimeInterval = 300
    private var continuousWorkSeconds: TimeInterval = 0
    private var lastBreakEnd: Date = Date()

    private var recentApps: [String] = []
    private var currentApp: String = ""
    private var sameAppSince: Date = Date()

    func start() {
        startIdleTracking()
        startAppTracking()
    }

    func stop() {
        idleTimer?.invalidate()
        trackingTimer?.invalidate()
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
    }

    // MARK: - Idle Detection

    private func startIdleTracking() {
        idleTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            self?.checkIdle()
        }
    }

    private func checkIdle() {
        let idleSeconds = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .mouseMoved)
        let keyIdle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        let minIdle = min(idleSeconds, keyIdle)

        let wasIdle = isIdle
        isIdle = minIdle > idleThreshold

        if isIdle && !wasIdle {
            delegate?.activityMonitor(self, idleStateChanged: true)
            let idleSince = Date().addingTimeInterval(-minIdle)
            pomodoroDetector.recordActivity(at: idleSince)
            if pomodoroDetector.checkForPomodoro(idleSince: idleSince, now: Date()) {
                delegate?.activityMonitor(self, pomodoroDetected: true)
            }
            if minIdle > 300 && minIdle < 900 {
                delegate?.activityMonitor(self, breakDetected: true)
            }
            continuousWorkSeconds = 0
        } else if !isIdle && wasIdle {
            delegate?.activityMonitor(self, idleStateChanged: false)
            lastBreakEnd = Date()
        }

        if !isIdle {
            pomodoroDetector.recordActivity(at: Date())
            continuousWorkSeconds += 5
        }
    }

    var isLongSession: Bool {
        continuousWorkSeconds > 7200
    }

    // MARK: - App Tracking

    private func startAppTracking() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(appChanged(_:)),
            name: NSWorkspace.didActivateApplicationNotification, object: nil
        )
        trackingTimer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.recentApps.removeAll()
        }
    }

    @objc private func appChanged(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let name = app.localizedName else { return }

        if name != currentApp {
            currentApp = name
            sameAppSince = Date()
            if !recentApps.contains(name) {
                recentApps.append(name)
            }
            delegate?.activityMonitor(self, frontAppChanged: name)
        }
    }

    var uniqueAppsLastHour: Int { recentApps.count }

    var sameAppDuration: TimeInterval {
        Date().timeIntervalSince(sameAppSince)
    }
}
