import AppKit
import TamaDeskCore

class AppDelegate: NSObject, NSApplicationDelegate, ActivityMonitorDelegate {
    private var petWindow: PetWindowController!
    private var menuBar: MenuBarController!
    private var activityMonitor: ActivityMonitor!
    private var gameTimer: Timer!
    private var petStore: PetStore!

    private var petState = PetState()
    private var behaviorFSM = BehaviorStateMachine()
    private var lastUpdateTime = Date()
    private var saveInterval: TimeInterval = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        petStore = PetStore(directory: PetStore.defaultDirectory)

        if let saved = try? petStore.load() {
            petState = saved
            if let lastActive = petState.lastActiveDate {
                let daysSinceLastActive = Calendar.current.dateComponents([.day], from: lastActive, to: Date()).day ?? 0
                petState.dayCount += daysSinceLastActive
            }
        }
        petState.lastActiveDate = Date()

        ProductivityMapper.applyMorningGreeting(&petState)

        petWindow = PetWindowController()
        petWindow.petScene.updatePhase(petState.phase)
        petWindow.show()

        menuBar = MenuBarController()
        menuBar.viewModel.petState = petState
        menuBar.viewModel.onFeed = { [weak self] in self?.feedPet() }
        menuBar.viewModel.onPlay = { [weak self] in self?.playWithPet() }

        activityMonitor = ActivityMonitor()
        activityMonitor.delegate = self
        activityMonitor.start()

        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.gameLoop()
        }
    }

    // MARK: - Game Loop

    private func gameLoop() {
        let now = Date()
        let elapsed = now.timeIntervalSince(lastUpdateTime)
        lastUpdateTime = now

        if !activityMonitor.isIdle {
            petState.totalActivitySeconds += elapsed
        }

        PetEngine.applyDecay(to: &petState, elapsedSeconds: elapsed)

        if activityMonitor.isLongSession {
            ProductivityMapper.applyLongSession(to: &petState, elapsedSeconds: elapsed)
        }

        if activityMonitor.sameAppDuration > 10800 {
            ProductivityMapper.applySameAppPenalty(&petState)
        }

        PetEngine.checkEvolution(&petState)

        behaviorFSM.update(
            pet: petState,
            isUserIdle: activityMonitor.isIdle,
            elapsedSeconds: elapsed
        )

        petWindow.petScene.updateBehavior(behaviorFSM.currentState)
        petWindow.petScene.updateWalkSpeed(energy: petState.energy)
        petWindow.petScene.updatePhase(petState.phase)

        menuBar.updateIcon(phase: petState.phase, isDepressed: petState.isDepressed)
        menuBar.viewModel.petState = petState

        saveInterval += elapsed
        if saveInterval > 30 {
            try? petStore.save(petState)
            saveInterval = 0
        }
    }

    // MARK: - Actions

    private func feedPet() {
        PetEngine.feed(&petState)
        behaviorFSM.triggerAction(.eat)
    }

    private func playWithPet() {
        PetEngine.play(&petState)
        behaviorFSM.triggerAction(.play)
    }

    // MARK: - ActivityMonitorDelegate

    func activityMonitor(_ monitor: ActivityMonitor, idleStateChanged isIdle: Bool) {
        if !isIdle {
            petState.lastActiveDate = Date()
        }
    }

    func activityMonitor(_ monitor: ActivityMonitor, frontAppChanged appName: String) {
        ProductivityMapper.applyAppVariety(&petState, uniqueAppsLastHour: monitor.uniqueAppsLastHour)
    }

    func activityMonitor(_ monitor: ActivityMonitor, pomodoroDetected: Bool) {
        ProductivityMapper.applyPomodoroCompleted(&petState)
        behaviorFSM.triggerAction(.celebrate)
    }

    func activityMonitor(_ monitor: ActivityMonitor, breakDetected: Bool) {
        ProductivityMapper.applyBreakTaken(&petState)
    }

    func applicationWillTerminate(_ notification: Notification) {
        try? petStore.save(petState)
        activityMonitor.stop()
    }
}
