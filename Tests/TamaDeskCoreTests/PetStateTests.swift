import XCTest
@testable import TamaDeskCore

final class PetStateTests: XCTestCase {
    func testNewPetStartsAsEgg() {
        let pet = PetState()
        XCTAssertEqual(pet.phase, .egg)
        XCTAssertNil(pet.adultForm)
    }

    func testNewPetHasFullStats() {
        let pet = PetState()
        XCTAssertEqual(pet.hunger, 80)
        XCTAssertEqual(pet.happiness, 80)
        XCTAssertEqual(pet.energy, 80)
        XCTAssertEqual(pet.curiosity, 80)
    }

    func testStatsClampTo0And100() {
        var pet = PetState()
        pet.hunger = 150
        XCTAssertEqual(pet.hunger, 100)
        pet.hunger = -20
        XCTAssertEqual(pet.hunger, 0)
    }

    func testIsDepressed() {
        var pet = PetState()
        pet.hunger = 5
        pet.happiness = 5
        pet.energy = 5
        pet.curiosity = 5
        XCTAssertTrue(pet.isDepressed)
    }

    func testNotDepressedIfOneStatAbove10() {
        var pet = PetState()
        pet.hunger = 5
        pet.happiness = 15
        pet.energy = 5
        pet.curiosity = 5
        XCTAssertFalse(pet.isDepressed)
    }

    func testCodableRoundTrip() throws {
        var pet = PetState()
        pet.phase = .juvenile
        pet.happiness = 42
        pet.totalActivitySeconds = 3600
        let data = try JSONEncoder().encode(pet)
        let decoded = try JSONDecoder().decode(PetState.self, from: data)
        XCTAssertEqual(decoded.phase, .juvenile)
        XCTAssertEqual(decoded.happiness, 42)
        XCTAssertEqual(decoded.totalActivitySeconds, 3600)
    }
}
