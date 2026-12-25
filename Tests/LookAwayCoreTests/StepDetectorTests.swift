import XCTest

@testable import LookAwayCore

final class StepDetectorTests: XCTestCase {
    private func maxStepCount(duration: Double, _ acceleration: (Double) -> Double) -> Int {
        var detector = StepDetector()
        var best = 0
        for index in 0..<Int(duration * 25) {
            let time = Double(index) / 25
            detector.update(verticalAcceleration: acceleration(time), at: time)
            best = max(best, detector.stepCount)
        }
        return best
    }

    /// A small deterministic wobble standing in for sensor noise.
    private func noise(_ time: Double) -> Double {
        0.015 * sin(time * 37.1) + 0.015 * sin(time * 61.7)
    }

    func testDetectsWalkingPaces() {
        for pace in [1.5, 1.8, 2.2] {
            let steps = maxStepCount(duration: 7) { 0.15 * sin(2 * .pi * pace * $0) + self.noise($0) }
            XCTAssertGreaterThanOrEqual(steps, 8, "\(pace) steps per second")
        }
    }

    func testIgnoresSittingStill() {
        XCTAssertLessThan(maxStepCount(duration: 60, noise), 3)
    }

    func testIgnoresSlowSwaying() {
        XCTAssertLessThan(maxStepCount(duration: 60) { 0.15 * sin(2 * .pi * 0.7 * $0) }, 3)
    }

    func testIgnoresOccasionalBumps() {
        XCTAssertLessThan(maxStepCount(duration: 60) { $0.truncatingRemainder(dividingBy: 5) < 0.1 ? 0.4 : -0.03 }, 3)
    }
}
