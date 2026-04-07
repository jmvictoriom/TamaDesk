import Foundation

public enum Phase: String, Codable, Equatable {
    case egg, baby, juvenile, adult
}

public enum AdultForm: String, Codable, Equatable {
    case kitsune, tanuki, fukurou, ryuu
}

public struct PetState: Codable, Equatable {
    public var phase: Phase = .egg
    public var adultForm: AdultForm? = nil
    public var createdAt: Date = Date()
    public var phaseStartedAt: Date = Date()

    // Stats — stored as raw values, clamped on access
    private var _hunger: Double = 80
    private var _happiness: Double = 80
    private var _energy: Double = 80
    private var _curiosity: Double = 80

    public var hunger: Double {
        get { _hunger }
        set { _hunger = min(100, max(0, newValue)) }
    }
    public var happiness: Double {
        get { _happiness }
        set { _happiness = min(100, max(0, newValue)) }
    }
    public var energy: Double {
        get { _energy }
        set { _energy = min(100, max(0, newValue)) }
    }
    public var curiosity: Double {
        get { _curiosity }
        set { _curiosity = min(100, max(0, newValue)) }
    }

    // Tracking for evolution
    public var totalActivitySeconds: TimeInterval = 0
    public var juvenileStatHistory: [[String: Double]] = []
    public var dayCount: Int = 0

    // Productivity
    public var pomodorosCompleted: Int = 0
    public var totalBreaksTaken: Int = 0
    public var consecutiveDaysActive: Int = 0
    public var lastActiveDate: Date? = nil

    public var isDepressed: Bool {
        hunger < 10 && happiness < 10 && energy < 10 && curiosity < 10
    }

    public var lowestStat: (name: String, value: Double) {
        let stats: [(String, Double)] = [
            ("hunger", hunger), ("happiness", happiness),
            ("energy", energy), ("curiosity", curiosity)
        ]
        return stats.min(by: { $0.1 < $1.1 }).map { (name: $0.0, value: $0.1) }!
    }

    public init() {}
}
