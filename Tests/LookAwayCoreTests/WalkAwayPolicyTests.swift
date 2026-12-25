import XCTest

@testable import LookAwayCore

final class WalkAwayPolicyTests: XCTestCase {
    private var policy = WalkAwayPolicy()

    override func setUp() {
        policy = WalkAwayPolicy()
    }

    func testWalkingWhileFacingTheScreen() {
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: false, stepCount: 50, hasSignal: true, at: 0))
    }

    func testWalkingWhileFacingAway() {
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: true, stepCount: 7, hasSignal: true, at: 0))
        XCTAssertTrue(policy.hasWalkedAway(isLookingAway: true, stepCount: 8, hasSignal: true, at: 1))
    }

    func testLosingSignalWhileFacingAway() {
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: false, at: 0))
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: false, at: 4.9))
        XCTAssertTrue(policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: false, at: 5.1))
    }

    func testRegainedSignalRestartsTheTimeout() {
        _ = policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: false, at: 0)
        _ = policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: true, at: 4)
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: true, stepCount: 0, hasSignal: false, at: 6))
    }

    func testRemovingAirPodsWhileFacingTheScreen() {
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: false, stepCount: 0, hasSignal: false, at: 0))
        XCTAssertFalse(policy.hasWalkedAway(isLookingAway: false, stepCount: 0, hasSignal: false, at: 20))
    }
}
