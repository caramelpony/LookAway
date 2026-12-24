import AppKit

/// Pauses Spotify and Apple Music, and later resumes only what it paused.
final class MediaController {
    static let players = ["com.spotify.client", "com.apple.Music"]

    /// Whether macOS refused to let the app control a player.
    private(set) var isAccessDenied = false

    private let queue = DispatchQueue(label: "dog.caramel.LookAway.media")
    private var pausedPlayers: [String] = []
    private let isRunning: (String) -> Bool
    private let runScript: ((String) -> String?)?

    /// The parameters exist so that tests don't touch real players.
    init(
        isRunning: @escaping (String) -> Bool = {
            !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty
        },
        runScript: ((String) -> String?)? = nil
    ) {
        self.isRunning = isRunning
        self.runScript = runScript
    }

    static func pauseScript(for player: String) -> String {
        """
        tell application id "\(player)"
            if player state is playing then
                pause
                return "paused"
            end if
        end tell
        """
    }

    static func resumeScript(for player: String) -> String {
        """
        tell application id "\(player)"
            if player state is paused then play
        end tell
        """
    }

    func pause() {
        queue.async { [self] in
            for player in Self.players where !pausedPlayers.contains(player) && isRunning(player) {
                if run(Self.pauseScript(for: player)) == "paused" { pausedPlayers.append(player) }
            }
        }
    }

    func resume() {
        queue.async { [self] in
            for player in pausedPlayers where isRunning(player) {
                _ = run(Self.resumeScript(for: player))
            }
            pausedPlayers = []
        }
    }

    func waitUntilIdle() {
        queue.sync {}
    }

    private func run(_ script: String) -> String? {
        runScript.map { $0(script) } ?? runOsascript(script)
    }

    private func runOsascript(_ script: String) -> String? {
        let process = Process()
        let output = Pipe()
        let errors = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        process.standardOutput = output
        process.standardError = errors
        do {
            try process.run()
        } catch {
            log.error("osascript failed to start: \(error.localizedDescription, privacy: .public)")
            return nil
        }
        let result = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        let message = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        process.waitUntilExit()
        if !message.isEmpty { log.error("osascript: \(message, privacy: .public)") }
        let isDenied = message.contains("-1743")  // errAEEventNotPermitted
        DispatchQueue.main.async { self.isAccessDenied = isDenied }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
