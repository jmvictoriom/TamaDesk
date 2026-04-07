import Foundation

public struct BehaviorStateMachine {
    public private(set) var currentState: BehaviorStateType = .idle
    private var timeInCurrentState: TimeInterval = 0
    private var rng: any RandomNumberGenerator

    private let actionDurations: [BehaviorStateType: TimeInterval] = [
        .eat: 3.0,
        .play: 4.0,
        .celebrate: 3.0,
    ]

    public init(randomSeed: UInt64? = nil) {
        if let seed = randomSeed {
            self.rng = SeededRNG(seed: seed)
        } else {
            self.rng = SystemRandomNumberGenerator()
        }
    }

    public mutating func triggerAction(_ action: PetAction) {
        switch action {
        case .eat: currentState = .eat
        case .play: currentState = .play
        case .celebrate: currentState = .celebrate
        }
        timeInCurrentState = 0
    }

    public mutating func update(pet: PetState, isUserIdle: Bool, elapsedSeconds: TimeInterval) {
        timeInCurrentState += elapsedSeconds

        if let duration = actionDurations[currentState], timeInCurrentState >= duration {
            currentState = .idle
            timeInCurrentState = 0
            return
        }

        if actionDurations.keys.contains(currentState) { return }

        if pet.energy < 20 || (isUserIdle && timeInCurrentState > 300) {
            transition(to: .sleep)
            return
        }

        if pet.lowestStat.value < 20 && currentState != .beg {
            transition(to: .beg)
            return
        }

        if currentState == .sleep && !isUserIdle && pet.energy >= 20 {
            transition(to: .idle)
            return
        }

        if currentState == .idle && pet.energy > 30 && timeInCurrentState > 5 {
            let roll = Double.random(in: 0...1, using: &rng)
            if roll < 0.4 {
                transition(to: .walk)
            }
        }

        if currentState == .walk && timeInCurrentState > 8 {
            let roll = Double.random(in: 0...1, using: &rng)
            if roll < 0.3 {
                transition(to: .idle)
            }
        }
    }

    private mutating func transition(to state: BehaviorStateType) {
        guard state != currentState else { return }
        currentState = state
        timeInCurrentState = 0
    }
}

struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9e3779b97f4a7c15
        var z = state
        z = (z ^ (z >> 30)) &* 0xbf58476d1ce4e5b9
        z = (z ^ (z >> 27)) &* 0x94d049bb133111eb
        return z ^ (z >> 31)
    }
}
