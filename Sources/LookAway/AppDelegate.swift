import AppKit
import LookAwayCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    let motion = HeadMotionSource()
    let media = MediaController()
    lazy var aboutWindow = AboutWindow()
    var tracker = GazeTracker()
    var isPaused = false
    var isCalibrating = false

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let hud = MessageHUD()
    private let cover = ScreenCover()
    private let feedback = Feedback()
    private let screenLock = ScreenLock()
    private var steps = StepDetector()
    private var walkAway = WalkAwayPolicy()
    private var calibrationSamples: [HeadDirection]?
    /// Keeps the screen covered after the AirPods disconnect while looking away, until it is clicked.
    private var staysCovered = false
    private var wasLookingAway = false
    private var shownStatus: AppStatus?

    func applicationDidFinishLaunching(_ notification: Notification) {
        Settings.registerDefaults()
        tracker.thresholdDegrees = Settings.thresholdDegrees

        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        statusItem.menu = menu

        cover.onClick = { [weak self] in self?.coverClicked() }
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.redrawCover() }
        screenLock.onLock = { [weak self] in self?.refresh() }
        screenLock.onUnlock = { [weak self] in self?.screenUnlocked() }

        motion.onSample = { [weak self] in self?.receive($0) }
        motion.onDisconnect = { [weak self] in self?.airPodsDisconnected() }
        motion.start()

        // Samples drive most updates; the timer notices when they stop.
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.refresh() }
        RunLoop.main.add(timer, forMode: .common)
        refresh()
    }

    // MARK: State

    var status: AppStatus {
        if motion.isAccessDenied { return .accessDenied }
        if let message = motion.errorMessage { return .failed(message) }
        if isCalibrating { return .calibrating }
        if isPaused { return .paused }
        if !motion.hasSignal { return .noSignal }
        if tracker.center == nil { return .uncalibrated }
        return tracker.isLookingAway ? .lookingAway : .watching
    }

    private var isLookingAway: Bool {
        !isPaused && !isCalibrating && (tracker.isLookingAway || staysCovered)
    }

    private func receive(_ sample: HeadSample) {
        calibrationSamples?.append(sample.direction)
        steps.update(verticalAcceleration: sample.verticalAcceleration, at: sample.time)
        if !isPaused && !isCalibrating { tracker.update(sample.direction, at: sample.time) }
        refresh()
    }

    private func airPodsDisconnected() {
        staysCovered = isLookingAway
        tracker.reset()
        refresh()
    }

    func refresh() {
        reactToLookingAway()
        lockIfWalkedAway()
        updateCover()
        updateStatusItem()
    }

    private func reactToLookingAway() {
        let isLookingAway = isLookingAway
        guard !screenLock.isLocked else { return }
        guard isLookingAway != wasLookingAway else { return }
        wasLookingAway = isLookingAway
        feedback.play(isLookingAway: isLookingAway)
        if !isLookingAway {
            media.resume()
        } else if Settings.isOn(.pauseMusic) {
            media.pause()
        }
    }

    private func lockIfWalkedAway() {
        let hasWalkedAway = walkAway.hasWalkedAway(
            isLookingAway: isLookingAway, stepCount: steps.stepCount, hasSignal: motion.hasSignal,
            at: ProcessInfo.processInfo.systemUptime)
        if hasWalkedAway && Settings.isOn(.lockOnWalk) { screenLock.lock() }
    }

    private func screenUnlocked() {
        staysCovered = false
        tracker.markLooking()
        steps.reset()
        refresh()
    }

    private func updateCover() {
        if isLookingAway && !screenLock.isLocked {
            cover.show(opacity: Settings.isOn(.dimOnly) ? 0.85 : 1)
        } else {
            cover.hide()
        }
    }

    func redrawCover() {
        cover.hide()
        refresh()
    }

    private func coverClicked() {
        if motion.hasSignal {
            calibrate()
        } else {
            staysCovered = false
            tracker.reset()
            refresh()
        }
    }

    private func updateStatusItem() {
        let status = status
        guard status != shownStatus else { return }
        shownStatus = status
        log.notice("Status: \(status.title, privacy: .public)")
        statusItem.button?.image = NSImage(systemSymbolName: status.symbolName, accessibilityDescription: status.title)
        statusItem.button?.toolTip = "LookAway: \(status.title)"
    }

    // MARK: Actions

    @objc func calibrate() {
        guard !isCalibrating, motion.hasSignal else { return }
        isCalibrating = true
        isPaused = false
        staysCovered = false
        tracker.reset()
        hud.show("Look at the middle of your screen…")
        refresh()
        // Leave time to look up from the menu before measuring.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.calibrationSamples = [] }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { self.finishCalibration() }
    }

    private func finishCalibration() {
        let samples = calibrationSamples ?? []
        calibrationSamples = nil
        isCalibrating = false
        if samples.count >= 5 {
            tracker.calibrate(with: samples)
            hud.show("Calibrated")
        } else {
            hud.show("No motion data. Are your AirPods in?")
        }
        refresh()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            if !self.isCalibrating { self.hud.hide() }
        }
    }

    @objc func togglePause() {
        isPaused.toggle()
        if isPaused { staysCovered = false }
        refresh()
    }
}
