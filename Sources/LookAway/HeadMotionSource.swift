import CoreMotion
import LookAwayCore

struct HeadSample {
    let direction: HeadDirection
    let time: TimeInterval
}

/// Streams head motion from connected AirPods. Everything is delivered on the main queue.
final class HeadMotionSource: NSObject, CMHeadphoneMotionManagerDelegate {
    var onSample: ((HeadSample) -> Void)?
    /// Yaw restarts from an arbitrary zero after this, so earlier directions are no longer comparable.
    var onDisconnect: (() -> Void)?
    private(set) var errorMessage: String?

    private let manager = CMHeadphoneMotionManager()
    private let signalTimeout = 2.0
    private var lastSample = -TimeInterval.infinity

    var hasSignal: Bool {
        ProcessInfo.processInfo.systemUptime - lastSample < signalTimeout
    }

    var isAccessDenied: Bool {
        [.denied, .restricted].contains(CMHeadphoneMotionManager.authorizationStatus())
    }

    func start() {
        manager.delegate = self
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            self?.receive(motion, error)
        }
    }

    private func receive(_ motion: CMDeviceMotion?, _ error: Error?) {
        if let error {
            errorMessage = error.localizedDescription
            log.error("Motion error: \(error.localizedDescription, privacy: .public)")
        }
        guard let motion else { return }
        errorMessage = nil
        lastSample = ProcessInfo.processInfo.systemUptime
        onSample?(
            HeadSample(
                direction: HeadDirection(yaw: motion.attitude.yaw, pitch: motion.attitude.pitch),
                time: motion.timestamp
            )
        )
    }

    func headphoneMotionManagerDidConnect(_ manager: CMHeadphoneMotionManager) {
        log.notice("AirPods connected")
    }

    func headphoneMotionManagerDidDisconnect(_ manager: CMHeadphoneMotionManager) {
        log.notice("AirPods disconnected")
        lastSample = -.infinity
        onDisconnect?()
    }
}
