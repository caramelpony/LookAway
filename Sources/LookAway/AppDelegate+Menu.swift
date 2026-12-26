import AppKit

/// The menu is rebuilt each time it opens.
extension AppDelegate: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let statusItem = menu.addItem(withTitle: statusTitle, action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        menu.addItem(.separator())

        let calibrateItem = menu.addItem(
            withTitle: "Calibrate: I'm Looking at the Screen", action: #selector(calibrate), keyEquivalent: "c")
        calibrateItem.isEnabled = motion.hasSignal && !isCalibrating
        menu.addItem(withTitle: isPaused ? "Resume" : "Pause", action: #selector(togglePause), keyEquivalent: "p")
        menu.addItem(.separator())

        menu.addSubmenu(titled: "Cover When Turned More Than", thresholdMenu())
        addCoverStyleItems(to: menu)
        menu.addItem(.separator())

        addToggle(.lockOnWalk, titled: "Lock Mac When I Walk Away", to: menu)
        addToggle(.pauseMusic, titled: "Pause Music When Looking Away", to: menu)
        if media.isAccessDenied {
            let title = "Music control is off in Privacy & Security > Automation"
            menu.addItem(withTitle: title, action: nil, keyEquivalent: "").isEnabled = false
        }
        let feedbackMenu = NSMenu()
        addToggle(.sounds, titled: "Sounds", to: feedbackMenu)
        addToggle(.haptics, titled: "Trackpad Haptics", to: feedbackMenu)
        menu.addSubmenu(titled: "Feedback", feedbackMenu)
        menu.addItem(.separator())

        menu.addItem(withTitle: "About LookAway", action: #selector(showAbout), keyEquivalent: "")
        menu.addItem(
            withTitle: "Quit LookAway", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    private var statusTitle: String {
        guard status == .watching || status == .lookingAway else { return status.title }
        return "\(status.title) (\(Int(tracker.angleFromCenter))° off center)"
    }

    private func thresholdMenu() -> NSMenu {
        let menu = NSMenu()
        for degrees in [15, 20, 25, 35, 45] {
            let item = menu.addItem(withTitle: "\(degrees)°", action: #selector(setThreshold), keyEquivalent: "")
            item.tag = degrees
            item.state = Int(tracker.thresholdDegrees) == degrees ? .on : .off
        }
        return menu
    }

    @objc private func setThreshold(_ sender: NSMenuItem) {
        Settings.thresholdDegrees = Double(sender.tag)
        tracker.thresholdDegrees = Double(sender.tag)
    }

    private func addCoverStyleItems(to menu: NSMenu) {
        for (title, dimOnly) in [("Cover Completely", false), ("Dim Only", true)] {
            let item = menu.addItem(withTitle: title, action: #selector(setCoverStyle), keyEquivalent: "")
            item.representedObject = dimOnly
            item.state = Settings.isOn(.dimOnly) == dimOnly ? .on : .off
        }
    }

    @objc private func setCoverStyle(_ sender: NSMenuItem) {
        guard let dimOnly = sender.representedObject as? Bool else { return }
        Settings.set(.dimOnly, to: dimOnly)
        redrawCover()
    }

    private func addToggle(_ toggle: Settings.Toggle, titled title: String, to menu: NSMenu) {
        let item = menu.addItem(withTitle: title, action: #selector(flipToggle), keyEquivalent: "")
        item.representedObject = toggle.rawValue
        item.state = Settings.isOn(toggle) ? .on : .off
    }

    @objc private func flipToggle(_ sender: NSMenuItem) {
        guard let name = sender.representedObject as? String, let toggle = Settings.Toggle(rawValue: name) else {
            return
        }
        Settings.set(toggle, to: !Settings.isOn(toggle))
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        aboutWindow.makeKeyAndOrderFront(nil)
    }
}

extension NSMenu {
    fileprivate func addSubmenu(titled title: String, _ submenu: NSMenu) {
        addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = submenu
    }
}
