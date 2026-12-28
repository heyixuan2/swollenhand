import AppKit

extension DeskSlapApp: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        func add(_ title: String, _ action: Selector?, on: Bool = false) {
            let m = NSMenuItem(title: title, action: action, keyEquivalent: "")
            m.target = self
            m.state = on ? .on : .off
            menu.addItem(m)
        }
        add(presser.status, nil)
        let today = workout.stats.day()
        add("今天拍了 \(today.slaps) 下，约 \(String(format: "%.2f", today.kcal)) 大卡…", #selector(showWorkout))
        menu.addItem(.separator())
        for p in places.all { add(p.name, #selector(pickPlace), on: p.name == places.active.name) }
        add("调整力度（现在 \(force(places.active.line))）…", #selector(adjust))
        add("校准新地方…", #selector(calibrate))
        menu.addItem(.separator())
        add("拍一下：\(action.label)…", #selector(chooseAction))
        menu.addItem(.separator())
        add("暂停", #selector(togglePause), on: paused)
        add("辅助功能设置…", #selector(openSettings))
        add("退出", #selector(quit))
    }

    @objc func pickPlace(_ m: NSMenuItem) {
        places.current = m.title
        places.store()
        listenAgain()
    }
    @objc func togglePause() {
        paused.toggle()
        item.button?.appearsDisabled = paused
    }
    @objc func openSettings() {
        let page = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        if let url = URL(string: page) { NSWorkspace.shared.open(url) }
    }
    @objc func quit() { NSApp.terminate(nil) }
}
