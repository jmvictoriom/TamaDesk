import XCTest
@testable import TamaDeskCore

final class BehaviorStateMachineTests: XCTestCase {
    func testStartsInIdle() {
        let fsm = BehaviorStateMachine()
        XCTAssertEqual(fsm.currentState, .idle)
    }

    func testTransitionsToSleepWhenEnergyLow() {
        var fsm = BehaviorStateMachine()
        var pet = PetState()
        pet.energy = 15
        fsm.update(pet: pet, isUserIdle: false, elapsedSeconds: 1)
        XCTAssertEqual(fsm.currentState, .sleep)
    }

    func testTransitionsToSleepWhenUserIdleLong() {
        var fsm = BehaviorStateMachine()
        var pet = PetState()
        pet.energy = 80
        fsm.update(pet: pet, isUserIdle: true, elapsedSeconds: 301) // >5 min
        XCTAssertEqual(fsm.currentState, .sleep)
    }

    func testTransitionsToBegWhenStatLow() {
        var fsm = BehaviorStateMachine()
        var pet = PetState()
        pet.hunger = 15
        pet.energy = 80
        fsm.update(pet: pet, isUserIdle: false, elapsedSeconds: 1)
        XCTAssertEqual(fsm.currentState, .beg)
    }

    func testTransitionsToEatOnFeed() {
        var fsm = BehaviorStateMachine()
        fsm.triggerAction(.eat)
        XCTAssertEqual(fsm.currentState, .eat)
    }

    func testTransitionsToPlayOnPlay() {
        var fsm = BehaviorStateMachine()
        fsm.triggerAction(.play)
        XCTAssertEqual(fsm.currentState, .play)
    }

    func testTransitionsToCelebrateOnPomodoro() {
        var fsm = BehaviorStateMachine()
        fsm.triggerAction(.celebrate)
        XCTAssertEqual(fsm.currentState, .celebrate)
    }

    func testActionStatesReturnToIdleAfterDuration() {
        var fsm = BehaviorStateMachine()
        fsm.triggerAction(.eat)
        XCTAssertEqual(fsm.currentState, .eat)
        var pet = PetState()
        fsm.update(pet: pet, isUserIdle: false, elapsedSeconds: 4)
        XCTAssertEqual(fsm.currentState, .idle)
    }

    func testWalkWhenIdleAndEnergyOk() {
        var fsm = BehaviorStateMachine(randomSeed: 42)
        var pet = PetState()
        pet.energy = 50
        fsm.update(pet: pet, isUserIdle: false, elapsedSeconds: 10)
        let possibleStates: Set<BehaviorStateType> = [.idle, .walk]
        XCTAssertTrue(possibleStates.contains(fsm.currentState))
    }
}
