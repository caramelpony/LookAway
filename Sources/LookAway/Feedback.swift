import AppKit

/// Subtle cues for covering and revealing the screen.
final class Feedback {
    private let volume: Float = 0.15
    private let awaySound = NSSound(named: "Tink")
    private let returnSound = NSSound(named: "Pop")

    func play(isLookingAway: Bool) {
        if Settings.isOn(.sounds), let sound = isLookingAway ? awaySound : returnSound {
            sound.stop()
            sound.volume = volume
            sound.play()
        }
        if Settings.isOn(.haptics) {
            // Only felt while a finger rests on the trackpad.
            NSHapticFeedbackManager.defaultPerformer.perform(
                isLookingAway ? .levelChange : .alignment, performanceTime: .now)
        }
    }
}
