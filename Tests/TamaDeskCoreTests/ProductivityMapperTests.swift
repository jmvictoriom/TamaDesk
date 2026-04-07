import XCTest
@testable import TamaDeskCore

final class ProductivityMapperTests: XCTestCase {
    func testPomodoroCompleted() {
        var pet = PetState()
        pet.happiness = 50
        pet.energy = 50
        ProductivityMapper.applyPomodoroCompleted(&pet)
        XCTAssertEqual(pet.happiness, 60) // +10
        XCTAssertEqual(pet.energy, 55)    // +5
        XCTAssertEqual(pet.pomodorosCompleted, 1)
    }

    func testBreakTaken() {
        var pet = PetState()
        pet.energy = 50
        ProductivityMapper.applyBreakTaken(&pet)
        XCTAssertEqual(pet.energy, 65) // +15
        XCTAssertEqual(pet.totalBreaksTaken, 1)
    }

    func testLongSessionPenalty() {
        var pet = PetState()
        pet.hunger = 80
        pet.energy = 80
        ProductivityMapper.applyLongSession(to: &pet, elapsedSeconds: 3600)
        // decay x2 for 1 hour: hunger -10, energy -4
        XCTAssertEqual(pet.hunger, 70, accuracy: 0.1)
        XCTAssertEqual(pet.energy, 76, accuracy: 0.1)
    }

    func testAppVarietyBoostsCuriosity() {
        var pet = PetState()
        pet.curiosity = 50
        ProductivityMapper.applyAppVariety(&pet, uniqueAppsLastHour: 4)
        XCTAssertEqual(pet.curiosity, 58) // +8 for 3+ apps
    }

    func testAppVarietyNoBonusUnder3() {
        var pet = PetState()
        pet.curiosity = 50
        ProductivityMapper.applyAppVariety(&pet, uniqueAppsLastHour: 2)
        XCTAssertEqual(pet.curiosity, 50) // no change
    }

    func testSameAppPenalty() {
        var pet = PetState()
        pet.curiosity = 50
        ProductivityMapper.applySameAppPenalty(&pet)
        XCTAssertEqual(pet.curiosity, 40) // -10
    }

    func testMorningGreeting() {
        var pet = PetState()
        pet.happiness = 50
        pet.lastActiveDate = Calendar.current.date(byAdding: .hour, value: -20, to: Date())
        ProductivityMapper.applyMorningGreeting(&pet)
        XCTAssertEqual(pet.happiness, 55) // +5, within 24h
    }

    func testMorningGreetingNoBonus() {
        var pet = PetState()
        pet.happiness = 50
        pet.lastActiveDate = Calendar.current.date(byAdding: .hour, value: -30, to: Date())
        ProductivityMapper.applyMorningGreeting(&pet)
        XCTAssertEqual(pet.happiness, 50) // no bonus, >24h
    }
}
