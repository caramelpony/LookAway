import Foundation

/// The direction the head is facing, in radians.
public struct HeadDirection: Equatable {
    public var yaw: Double
    public var pitch: Double

    public init(yaw: Double, pitch: Double) {
        self.yaw = yaw
        self.pitch = pitch
    }

    /// The angle between two directions, in degrees. Sideways head tilt has no effect.
    func angle(to other: HeadDirection) -> Double {
        let dot = cos(pitch) * cos(other.pitch) * cos(yaw - other.yaw) + sin(pitch) * sin(other.pitch)
        return acos(min(1, max(-1, dot))) * 180 / .pi
    }
}

/// Decides whether the head is turned away from a calibrated direction.
public struct GazeTracker {
    /// How far the head must turn, in degrees, to count as looking away.
    public var thresholdDegrees: Double
    public private(set) var center: HeadDirection?
    public private(set) var isLookingAway = false
    public private(set) var angleFromCenter = 0.0

    /// Seconds the head must stay turned, so that quick glances are ignored.
    private let awayDelay = 0.4
    /// Looking back needs a smaller angle than looking away, which prevents flicker at the edge.
    private let returnRatio = 0.75
    /// AirPods have no compass, so yaw drifts. The center follows it with this time constant, in seconds.
    private let recenterTime = 60.0
    private var awaySince: TimeInterval?
    private var lastUpdate: TimeInterval?

    public init(thresholdDegrees: Double = 25) {
        self.thresholdDegrees = thresholdDegrees
    }

    /// Uses the average of `samples` as the direction of the screen.
    public mutating func calibrate(with samples: [HeadDirection]) {
        guard !samples.isEmpty else { return }
        reset()
        let sinSum = samples.reduce(0) { $0 + sin($1.yaw) }
        let cosSum = samples.reduce(0) { $0 + cos($1.yaw) }
        let pitchSum = samples.reduce(0) { $0 + $1.pitch }
        center = HeadDirection(yaw: atan2(sinSum, cosSum), pitch: pitchSum / Double(samples.count))
    }

    /// Forgets the calibration.
    public mutating func reset() {
        self = GazeTracker(thresholdDegrees: thresholdDegrees)
    }

    /// Counts as looking at the screen again, keeping the calibration.
    public mutating func markLooking() {
        isLookingAway = false
        awaySince = nil
    }

    public mutating func update(_ direction: HeadDirection, at time: TimeInterval) {
        guard let center else { return }
        let elapsed = min(max(time - (lastUpdate ?? time), 0), 0.1)
        lastUpdate = time
        angleFromCenter = direction.angle(to: center)

        if isLookingAway {
            if angleFromCenter < thresholdDegrees * returnRatio {
                isLookingAway = false
                awaySince = nil
            }
        } else if angleFromCenter > thresholdDegrees {
            let since = awaySince ?? time
            awaySince = since
            isLookingAway = time - since >= awayDelay
        } else {
            awaySince = nil
            if angleFromCenter < thresholdDegrees / 2 {
                let yawOffset = atan2(sin(direction.yaw - center.yaw), cos(direction.yaw - center.yaw))
                self.center?.yaw += yawOffset * elapsed / recenterTime
            }
        }
    }
}
