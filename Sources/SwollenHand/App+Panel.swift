import SwiftUI

/// Has no title bar, and takes keys without taking the front from the app the user is in.
final class GlassPanel: NSPanel {
    override var canBecomeKey: Bool { true }

    init(_ content: NSView) {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        contentView = content
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        isReleasedWhenClosed = false
    }
}

extension SwollenHandApp {
    func connectPanel() {
        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        item.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
        settings.onChange = { $0.store() }
        model.onNewLine = { [weak self] in self?.listenAgain() }
        model.onCalibrate = { [weak self] in
            self?.hidePanel(next: true)
            self?.calibrate()
        }
        model.onAskPermission = { [weak self] in
            self?.askForPermission()  // puts the app in the list, if it is not there
            self?.model.askedPermission = true
            let page = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            if let url = URL(string: page) { NSWorkspace.shared.open(url, configuration: config) }
        }
        model.onChooseSound = { [weak self] in self?.chooseSound(for: $0) }
        model.onQuit = { NSApp.terminate(nil) }
    }

    @objc func togglePanel() {
        if panel == nil { showPanel() } else { hidePanel() }
    }

    func showPanel() {
        guard panel == nil else { return }
        NSApp.unhideWithoutActivation()
        model.forgetTries()
        model.trusted = AXIsProcessTrusted()
        let top = panelTop()
        let view = PanelView(model: model, presser: presser, settings: settings, sounds: sounds)
            .onGeometryChange(for: CGSize.self) {
                $0.size
            } action: { [weak self] in
                self?.place($0, below: top)
            }
        let content = NSHostingView(rootView: view)
        let size = content.fittingSize
        content.sizingOptions = []  // from here on the window follows the view, not the other way round
        let new = GlassPanel(content)
        panel = new
        place(size, below: top)
        new.makeKeyAndOrderFront(nil)
        listenAgain()
        closeWhenLeft()
        DispatchQueue.main.async { self.item.button?.highlight(self.panel != nil) }
    }

    /// `next` is a window of our own that takes over, so the front is not given back.
    func hidePanel(next: Bool = false) {
        guard let old = panel else { return }
        for undo in whilePanelIsOpen { undo() }
        whilePanelIsOpen = []
        settings.recording = false
        presser.forgetProblem()
        panel = nil
        old.orderOut(nil)
        old.contentView = nil
        item.button?.highlight(false)
        listenAgain()
        // Gives the front back to the app the user came from, whose own dictation may be wanted next.
        if NSApp.isActive, !next, window?.isVisible != true { NSApp.hide(nil) }
        if firstRun, UserDefaults.standard.bool(forKey: "calibrated") {
            firstRun = false
            askForPermission()
        }
    }

    /// A click elsewhere or another app coming to the front closes it, as with any menu.
    private func closeWhenLeft() {
        let clicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.hidePanel()
        }
        let centre = NSWorkspace.shared.notificationCenter
        let switching = centre.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            if app != .current { self?.hidePanel() }
        }
        let permission = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            let trusted = AXIsProcessTrusted()
            guard let self, model.trusted != trusted else { return }
            model.trusted = trusted
            if trusted { presser.forgetProblem() }  // it was most likely about this
        }
        whilePanelIsOpen = [
            { if let clicks { NSEvent.removeMonitor(clicks) } }, { centre.removeObserver(switching) },
            { permission.invalidate() },
        ]
    }

    /// Where the middle of its upper edge goes: under the icon, or in the middle if the icon is not to be seen.
    private func panelTop() -> CGPoint {
        if let icon = item.button?.window, let screen = icon.screen,
            let top = Self.panelTop(
                icon: icon.frame, screen: screen.frame,
                besideNotch: [screen.auxiliaryTopLeftArea, screen.auxiliaryTopRightArea].compactMap { $0 })
        {
            return top
        }
        let free = NSScreen.main?.visibleFrame ?? .zero
        return CGPoint(x: free.midX, y: free.maxY - 6)
    }

    /// Nil for an icon the system has left out: that one is behind the notch, or not in the menu bar at all.
    static func panelTop(icon: CGRect, screen: CGRect, besideNotch: [CGRect]) -> CGPoint? {
        guard icon.height > 0, screen.maxY - icon.maxY < 20 else { return nil }
        guard besideNotch.isEmpty || besideNotch.contains(where: { $0.minX...$0.maxX ~= icon.midX }) else { return nil }
        return CGPoint(x: icon.midX, y: icon.minY - 6)
    }

    private func place(_ size: CGSize, below top: CGPoint) {
        guard let panel, size.width > 0 else { return }
        let screen = NSScreen.screens.first { $0.frame.contains(top) } ?? NSScreen.main
        let free = (screen?.visibleFrame ?? .zero).insetBy(dx: 8 - PanelView.margin, dy: 0)
        let x = min(max(top.x - size.width / 2, free.minX), free.maxX - size.width)
        let y = top.y + PanelView.margin - size.height
        panel.setFrame(NSRect(x: x, y: y, width: size.width, height: size.height), display: true)
    }

    private func chooseSound(for moment: SlapSounds.Moment) {
        hidePanel(next: true)
        NSApp.activate(ignoringOtherApps: true)
        let files = NSOpenPanel()
        files.allowedContentTypes = [.audio]
        files.begin { [weak self] answer in
            if answer == .OK, let file = files.url { self?.sounds.use(file, for: moment) }
            self?.showPanel()
        }
    }
}
