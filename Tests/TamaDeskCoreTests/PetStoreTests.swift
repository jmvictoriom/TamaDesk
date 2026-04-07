import XCTest
@testable import TamaDeskCore

final class PetStoreTests: XCTestCase {
    var tempDir: URL!

    override func setUp() {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try! FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDir)
    }

    func testSaveAndLoad() throws {
        let store = PetStore(directory: tempDir)
        var pet = PetState()
        pet.phase = .juvenile
        pet.hunger = 42
        pet.pomodorosCompleted = 7
        try store.save(pet)
        let loaded = try store.load()
        XCTAssertEqual(loaded.phase, .juvenile)
        XCTAssertEqual(loaded.hunger, 42)
        XCTAssertEqual(loaded.pomodorosCompleted, 7)
    }

    func testLoadReturnsNilWhenNoFile() {
        let store = PetStore(directory: tempDir)
        XCTAssertNil(try? store.load())
    }

    func testOverwritesPreviousSave() throws {
        let store = PetStore(directory: tempDir)
        var pet1 = PetState()
        pet1.happiness = 10
        try store.save(pet1)
        var pet2 = PetState()
        pet2.happiness = 90
        try store.save(pet2)
        let loaded = try store.load()
        XCTAssertEqual(loaded.happiness, 90)
    }
}
