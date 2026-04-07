import Foundation

public enum PetEngine {
    // Decay rates per hour
    private static let hungerDecay: Double = 5.0
    private static let happinessDecay: Double = 3.0
    private static let energyDecay: Double = 2.0
    private static let curiosityDecay: Double = 1.0

    public static func applyDecay(to pet: inout PetState, elapsedSeconds: TimeInterval) {
        let hours = elapsedSeconds / 3600.0
        let multiplier: Double = pet.phase == .baby ? 1.5 : 1.0

        pet.hunger -= hungerDecay * hours * multiplier
        pet.happiness -= happinessDecay * hours * multiplier
        pet.energy -= energyDecay * hours * multiplier
        pet.curiosity -= curiosityDecay * hours * multiplier
    }

    public static func feed(_ pet: inout PetState) {
        pet.hunger += 20
    }

    public static func play(_ pet: inout PetState) {
        pet.happiness += 15
    }

    // MARK: - Evolution

    public static func checkEvolution(_ pet: inout PetState) {
        switch pet.phase {
        case .egg:
            if pet.totalActivitySeconds >= 3600 {
                pet.phase = .baby
                pet.phaseStartedAt = Date()
            }
        case .baby:
            if pet.dayCount >= 4 {
                pet.phase = .juvenile
                pet.phaseStartedAt = Date()
            }
        case .juvenile:
            if pet.dayCount >= 11 {
                let averages = computeJuvenileAverages(pet.juvenileStatHistory)
                pet.adultForm = determineAdultForm(
                    avgHappiness: averages.happiness,
                    avgEnergy: averages.energy,
                    avgCuriosity: averages.curiosity
                )
                pet.phase = .adult
                pet.phaseStartedAt = Date()
            }
        case .adult:
            break
        }
    }

    public static func determineAdultForm(avgHappiness: Double, avgEnergy: Double, avgCuriosity: Double) -> AdultForm {
        // Ryuu requires all stats >= 60 average
        if avgHappiness >= 60 && avgEnergy >= 60 && avgCuriosity >= 60 {
            let spread = [avgHappiness, avgEnergy, avgCuriosity]
            let maxVal = spread.max()!
            let minVal = spread.min()!
            if maxVal - minVal < 15 {
                return .ryuu
            }
        }

        let stats: [(AdultForm, Double)] = [
            (.kitsune, avgHappiness),
            (.tanuki, avgEnergy),
            (.fukurou, avgCuriosity),
        ]
        return stats.max(by: { $0.1 < $1.1 })!.0
    }

    private static func computeJuvenileAverages(_ history: [[String: Double]]) -> (happiness: Double, energy: Double, curiosity: Double) {
        guard !history.isEmpty else { return (50, 50, 50) }
        let count = Double(history.count)
        let happiness = history.compactMap { $0["happiness"] }.reduce(0, +) / count
        let energy = history.compactMap { $0["energy"] }.reduce(0, +) / count
        let curiosity = history.compactMap { $0["curiosity"] }.reduce(0, +) / count
        return (happiness, energy, curiosity)
    }
}
