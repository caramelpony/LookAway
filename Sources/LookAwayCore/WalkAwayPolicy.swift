import Foundation

/// Decides when looking away has become walking away.
///
/// Steps only count while facing away, so pacing or using a treadmill in front of the screen is fine.
public struct WalkAwayPolicy {
    private let requiredSteps = 8
    /// Seconds without motion data, while facing away, that count as being out of range.
    private let signalTimeout = 5.0
    private var signalLostSince: TimeInterval?

    public init() {}

    public mutating func hasWalkedAway(
        isLookingAway: Bool, stepCount: Int, hasSignal: Bool, at time: TimeInterval
    ) -> Bool {
        guard isLookingAway else {
            signalLostSince = nil
            return false
        }
        if hasSignal {
            signalLostSince = nil
            return stepCount >= requiredSteps
        }
        let since = signalLostSince ?? time
        signalLostSince = since
        return time - since >= signalTimeout
    }
}
