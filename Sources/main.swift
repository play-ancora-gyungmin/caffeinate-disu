import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!
    private var child: Process?
    private var toggleItem: NSMenuItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        toggleItem = NSMenuItem(title: "", action: #selector(toggle), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(NSMenuItem.separator())
        let quit = NSMenuItem(title: "종료", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        item.menu = menu
        start()
    }

    private func start() {
        guard child == nil else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        // Bind assertions to this app so they expire even if the app is force-quit.
        process.arguments = ["-disu", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        do {
            try process.run()
            child = process
            process.terminationHandler = { [weak self] process in
                DispatchQueue.main.async {
                    guard let self, self.child === process else { return }
                    self.child = nil
                    self.refresh()
                }
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "caffeinate를 실행할 수 없습니다"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
        refresh()
    }

    private func stop() {
        let process = child
        child = nil
        if let process, process.isRunning { process.terminate() }
        refresh()
    }

    private func refresh() {
        let active = child?.isRunning == true
        item.button?.title = active ? "☕ ON" : "☕ OFF"
        item.button?.toolTip = active ? "잠자기 방지 실행 중 · caffeinate -disu" : "잠자기 방지 꺼짐"
        toggleItem.title = active ? "잠자기 방지 끄기" : "잠자기 방지 켜기"
    }

    @objc private func toggle() { child == nil ? start() : stop() }
    @objc private func quitApp() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) { stop() }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
