import Foundation

/// Preferences stored in the user defaults.
enum Settings {
    private static let defaults = UserDefaults.standard
    private static let thresholdKey = "threshold"

    static func registerDefaults() {
        defaults.register(defaults: [
            thresholdKey: 25.0
        ])
    }

    static var thresholdDegrees: Double {
        get { defaults.double(forKey: thresholdKey) }
        set { defaults.set(newValue, forKey: thresholdKey) }
    }
}
