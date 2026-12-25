import Foundation

/// Counts regular footsteps in vertical head acceleration.
public struct StepDetector {
    /// Consecutive steps at a steady walking pace.
    public private(set) var stepCount = 0

    private let smoothing = 0.4
    private let peakThreshold = 0.04
    private let rearmThreshold = -0.02
    private let stepInterval = 0.3...0.9
    private let intervalTolerance = 0.35
    private var smoothed = 0.0
    private var isArmed = true
    private var lastStep: TimeInterval?
    private var averageInterval: Double?

    public init() {}

    public mutating func reset() {
        self = StepDetector()
    }

    /// - Parameter verticalAcceleration: Acceleration along gravity, without gravity itself, in g.
    public mutating func update(verticalAcceleration: Double, at time: TimeInterval) {
        smoothed += smoothing * (verticalAcceleration - smoothed)
        if smoothed < rearmThreshold { isArmed = true }
        if let lastStep, time - lastStep > stepInterval.upperBound {
            stepCount = 0
            self.lastStep = nil
            averageInterval = nil
        }
        guard isArmed, smoothed > peakThreshold else { return }
        isArmed = false
        registerPeak(at: time)
    }

    private mutating func registerPeak(at time: TimeInterval) {
        defer { lastStep = time }
        guard let lastStep else {
            stepCount = 1
            return
        }
        let interval = time - lastStep
        let isSteady = averageInterval.map { abs(interval - $0) < intervalTolerance * $0 } ?? true
        if stepInterval.contains(interval), isSteady {
            stepCount += 1
            averageInterval = averageInterval.map { 0.7 * $0 + 0.3 * interval } ?? interval
        } else {
            stepCount = 1
            averageInterval = nil
        }
    }
}
