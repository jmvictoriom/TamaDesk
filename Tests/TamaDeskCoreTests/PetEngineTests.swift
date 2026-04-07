import XCTest
@testable import TamaDeskCore

final class PetEngineTests: XCTestCase {
    func testDecayOneHour() {
        var pet = PetState()
        pet.hunger = 80
        pet.happiness = 80
        pet.energy = 80
        pet.curiosity = 80
        PetEngine.applyDecay(to: &pet, elapsedSeconds: 3600)
        XCTAssertEqual(pet.hunger, 75, accuracy: 0.1)   // -5/hr
        XCTAssertEqual(pet.happiness, 77, accuracy: 0.1) // -3/hr
        XCTAssertEqual(pet.energy, 78, accuracy: 0.1)    // -2/hr
        XCTAssertEqual(pet.curiosity, 79, accuracy: 0.1) // -1/hr
    }

    func testBabyDecaysFaster() {
        var pet = PetState()
        pet.phase = .baby
        pet.hunger = 80
        PetEngine.applyDecay(to: &pet, elapsedSeconds: 3600)
        XCTAssertEqual(pet.hunger, 72.5, accuracy: 0.1) // -5 * 1.5 = -7.5/hr
    }

    func testFeedPet() {
        var pet = PetState()
        pet.hunger = 30
        PetEngine.feed(&pet)
        XCTAssertEqual(pet.hunger, 50) // +20
    }

    func testPlayWithPet() {
        var pet = PetState()
        pet.happiness = 30
        PetEngine.play(&pet)
        XCTAssertEqual(pet.happiness, 45) // +15
    }

    func testDecayDoesNotGoBelowZero() {
        var pet = PetState()
        pet.hunger = 2
        PetEngine.applyDecay(to: &pet, elapsedSeconds: 3600)
        XCTAssertEqual(pet.hunger, 0, accuracy: 0.1)
    }

    func testEggHatchesAfterOneHourActivity() {
        var pet = PetState()
        XCTAssertEqual(pet.phase, .egg)
        pet.totalActivitySeconds = 3599
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .egg)
        pet.totalActivitySeconds = 3600
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .baby)
    }

    func testBabyToJuvenileAtDay4() {
        var pet = PetState()
        pet.phase = .baby
        pet.dayCount = 3
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .baby)
        pet.dayCount = 4
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .juvenile)
    }

    func testJuvenileToAdultAtDay11() {
        var pet = PetState()
        pet.phase = .juvenile
        pet.dayCount = 10
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .juvenile)
        pet.dayCount = 11
        pet.juvenileStatHistory = [
            ["hunger": 70, "happiness": 90, "energy": 60, "curiosity": 50],
            ["hunger": 65, "happiness": 85, "energy": 55, "curiosity": 45],
        ]
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.phase, .adult)
        XCTAssertEqual(pet.adultForm, .kitsune) // happiness dominant
    }

    func testRyuuFormRequiresAllStatsHigh() {
        var pet = PetState()
        pet.phase = .juvenile
        pet.dayCount = 11
        pet.juvenileStatHistory = [
            ["hunger": 70, "happiness": 75, "energy": 70, "curiosity": 65],
            ["hunger": 68, "happiness": 72, "energy": 68, "curiosity": 62],
        ]
        PetEngine.checkEvolution(&pet)
        XCTAssertEqual(pet.adultForm, .ryuu) // all averages >= 60
    }

    func testDetermineFormByDominantStat() {
        XCTAssertEqual(PetEngine.determineAdultForm(avgHappiness: 80, avgEnergy: 50, avgCuriosity: 60), .kitsune)
        XCTAssertEqual(PetEngine.determineAdultForm(avgHappiness: 50, avgEnergy: 80, avgCuriosity: 60), .tanuki)
        XCTAssertEqual(PetEngine.determineAdultForm(avgHappiness: 50, avgEnergy: 60, avgCuriosity: 80), .fukurou)
    }
}
