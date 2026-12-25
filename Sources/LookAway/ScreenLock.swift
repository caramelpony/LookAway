import Foundation

/// Locks the Mac and reports when it is locked or unlocked.
final class ScreenLock {
    var onUnlock: (() -> Void)?
    var onLock: (() -> Void)?
    private(set) var isLocked = false
    private(set) var isRequested = false

    init() {
        let center = DistributedNotificationCenter.default()
        center.addObserver(forName: .init("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in
            self?.isLocked = true
            self?.onLock?()
        }
        center.addObserver(forName: .init("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            self?.isLocked = false
            self?.isRequested = false
            self?.onUnlock?()
        }
    }

    func lock() {
        guard !isLocked, !isRequested else { return }
        isRequested = true
        let succeeded = Self.lockImmediately()
        log.notice("Locking the screen, call succeeded: \(succeeded, privacy: .public)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            guard let self, self.isRequested, !self.isLocked else { return }
            log.error("Lock not confirmed, sleeping the display instead")
            Self.sleepDisplay()
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                if !self.isLocked { self.isRequested = false }
            }
        }
    }

    /// macOS has no public API for this. It is the private call behind the system's own Lock Screen command.
    private static func lockImmediately() -> Bool {
        let path = "/System/Library/PrivateFrameworks/login.framework/Versions/Current/login"
        guard let library = dlopen(path, RTLD_LAZY), let symbol = dlsym(library, "SACLockScreenImmediate") else {
            return false
        }
        typealias LockFunction = @convention(c) () -> Int32
        return unsafeBitCast(symbol, to: LockFunction.self)() == 0
    }

    /// This also locks when macOS is set to require a password immediately.
    private static func sleepDisplay() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        process.arguments = ["displaysleepnow"]
        try? process.run()
    }
}
