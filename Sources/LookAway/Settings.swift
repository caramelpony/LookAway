import Foundation

/// Preferences stored in the user defaults.
enum Settings {
    enum Toggle: String {
        case dimOnly
        case sounds
        case haptics
        case pauseMusic
        case lockOnWalk
    }

    private static let defaults = UserDefaults.standard
    private static let thresholdKey = "threshold"

    static func registerDefaults() {
        defaults.register(defaults: [
            thresholdKey: 25.0,
            Toggle.sounds.rawValue: true,
            Toggle.haptics.rawValue: true,
            Toggle.lockOnWalk.rawValue: true,
        ])
    }

    static var thresholdDegrees: Double {
        get { defaults.double(forKey: thresholdKey) }
        set { defaults.set(newValue, forKey: thresholdKey) }
    }

    static func isOn(_ toggle: Toggle) -> Bool {
        defaults.bool(forKey: toggle.rawValue)
    }

    static func set(_ toggle: Toggle, to isOn: Bool) {
        defaults.set(isOn, forKey: toggle.rawValue)
    }
}
