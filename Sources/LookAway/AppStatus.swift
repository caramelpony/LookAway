/// What the menu bar icon and the first menu line show.
enum AppStatus: Equatable {
    case accessDenied
    case failed(String)
    case calibrating
    case paused
    case noSignal
    case uncalibrated
    case watching
    case lookingAway

    var title: String {
        switch self {
        case .accessDenied: "Motion access is off in System Settings"
        case .failed(let message): "Motion error: \(message)"
        case .calibrating: "Calibrating…"
        case .paused: "Paused"
        case .noSignal: "No motion data. Put your AirPods in"
        case .uncalibrated: "Not calibrated yet"
        case .watching: "Watching"
        case .lookingAway: "Looking away"
        }
    }

    var symbolName: String {
        switch self {
        case .accessDenied, .failed: "exclamationmark.triangle"
        case .calibrating, .uncalibrated: "scope"
        case .paused: "pause.circle"
        case .noSignal: "airpodspro"
        case .watching: "eye"
        case .lookingAway: "eye.slash"
        }
    }
}
