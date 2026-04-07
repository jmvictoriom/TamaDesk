import Foundation

public enum ProductivityMapper {
    public static func applyPomodoroCompleted(_ pet: inout PetState) {
        pet.happiness += 10
        pet.energy += 5
        pet.pomodorosCompleted += 1
    }

    public static func applyBreakTaken(_ pet: inout PetState) {
        pet.energy += 15
        pet.totalBreaksTaken += 1
    }

    public static func applyLongSession(to pet: inout PetState, elapsedSeconds: TimeInterval) {
        let hours = elapsedSeconds / 3600.0
        pet.hunger -= 10.0 * hours
        pet.energy -= 4.0 * hours
    }

    public static func applyAppVariety(_ pet: inout PetState, uniqueAppsLastHour: Int) {
        if uniqueAppsLastHour >= 3 {
            pet.curiosity += 8
        }
    }

    public static func applySameAppPenalty(_ pet: inout PetState) {
        pet.curiosity -= 10
    }

    public static func applyMorningGreeting(_ pet: inout PetState) {
        guard let lastActive = pet.lastActiveDate else { return }
        let hoursSinceLastActive = Date().timeIntervalSince(lastActive) / 3600
        if hoursSinceLastActive <= 24 {
            pet.happiness += 5
        }
    }
}
