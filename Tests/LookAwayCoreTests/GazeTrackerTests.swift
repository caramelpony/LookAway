import XCTest

@testable import LookAwayCore

final class GazeTrackerTests: XCTestCase {
    private let sampleRate = 25.0

    private func direction(yaw: Double, pitch: Double = -30) -> HeadDirection {
        HeadDirection(yaw: yaw * .pi / 180, pitch: pitch * .pi / 180)
    }

    private func calibratedTracker(yaw: Double = 0) -> GazeTracker {
        var tracker = GazeTracker()
        tracker.calibrate(with: [direction(yaw: yaw)])
        return tracker
    }

    /// Holds one direction for `duration` seconds.
    private func hold(
        _ tracker: inout GazeTracker, yaw: Double, pitch: Double = -30, from start: Double = 0, for duration: Double
    ) {
        for index in 0...Int(duration * sampleRate) {
            tracker.update(direction(yaw: yaw, pitch: pitch), at: start + Double(index) / sampleRate)
        }
    }

    func testUncalibratedTrackerNeverLooksAway() {
        var tracker = GazeTracker()
        hold(&tracker, yaw: 90, for: 2)
        XCTAssertFalse(tracker.isLookingAway)
    }

    func testSmallMovementsAreIgnored() {
        var tracker = calibratedTracker()
        hold(&tracker, yaw: 10, for: 5)
        XCTAssertFalse(tracker.isLookingAway)
    }

    func testBriefGlancesAreIgnored() {
        var tracker = calibratedTracker()
        hold(&tracker, yaw: 60, for: 0.2)
        XCTAssertFalse(tracker.isLookingAway)
    }

    func testTurningAwayAndBack() {
        var tracker = calibratedTracker()
        hold(&tracker, yaw: 60, for: 1)
        XCTAssertTrue(tracker.isLookingAway)
        hold(&tracker, yaw: 25, from: 2, for: 1)
        XCTAssertLessThan(tracker.angleFromCenter, tracker.thresholdDegrees)
        XCTAssertTrue(tracker.isLookingAway, "just inside the threshold must not flicker")
        hold(&tracker, yaw: 5, from: 4, for: 0)
        XCTAssertFalse(tracker.isLookingAway)
    }

    func testLookingUpCountsAsAway() {
        var tracker = calibratedTracker()
        hold(&tracker, yaw: 0, pitch: 15, for: 1)
        XCTAssertTrue(tracker.isLookingAway)
    }

    func testYawWrapsAround() {
        var tracker = calibratedTracker(yaw: 179)
        hold(&tracker, yaw: -176, for: 1)
        XCTAssertFalse(tracker.isLookingAway)
        XCTAssertLessThan(tracker.angleFromCenter, 6)
    }

    func testSlowDriftIsFollowed() {
        var tracker = calibratedTracker()
        for index in 0..<Int(30 * 60 * sampleRate) {
            let time = Double(index) / sampleRate
            tracker.update(direction(yaw: time / 60), at: time)
            XCTAssertFalse(tracker.isLookingAway)
        }
    }

    func testSlowDeliberateTurnIsNotFollowed() {
        var tracker = calibratedTracker()
        for index in 0..<Int(10 * sampleRate) {
            let time = Double(index) / sampleRate
            tracker.update(direction(yaw: 5 * time), at: time)
        }
        XCTAssertTrue(tracker.isLookingAway)
    }

    func testResetKeepsThreshold() {
        var tracker = GazeTracker(thresholdDegrees: 40)
        tracker.calibrate(with: [direction(yaw: 0)])
        tracker.reset()
        XCTAssertNil(tracker.center)
        XCTAssertEqual(tracker.thresholdDegrees, 40)
    }
}
