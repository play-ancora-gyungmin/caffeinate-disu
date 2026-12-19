import AppKit

@MainActor
final class StatusBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let toggleItem = NSMenuItem()
    private let session: SessionManager

    init(session: SessionManager) {
        self.session = session
        super.init()
        let menu = NSMenu()
        menu.autoenablesItems = false
        toggleItem.target = self
        toggleItem.action = #selector(toggle)
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: String(localized: "Quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
        item.menu = menu
    }

    func refresh(_ state: SessionManager.State) {
        let display: (String, String, String)
        switch state {
        case .off:
            display = ("OFF", String(localized: "Sleep prevention is off"), String(localized: "Turn On"))
        case .running:
            display = ("ON", String(localized: "Sleep prevention is on · caffeinate -disu"), String(localized: "Turn Off"))
        case .starting:
            display = ("…", String(localized: "Starting…"), String(localized: "Turn Off"))
        case .stopping, .startFailed:
            display = ("…", String(localized: "Stopping…"), String(localized: "Stopping…"))
        case .interrupted:
            display = ("!", String(localized: "Sleep prevention failed or stopped unexpectedly"), String(localized: "Retry Start"))
        case .stopFailed:
            display = ("!", String(localized: "Could not stop sleep prevention"), String(localized: "Retry Stop"))
        }
        item.button?.title = "☕ " + display.0
        item.button?.toolTip = display.1
        toggleItem.title = display.2
        toggleItem.isEnabled = state != .stopping && state != .startFailed
    }

    @objc private func toggle() {
        switch session.state {
        case .off, .interrupted: session.start()
        default: session.stop()
        }
    }
}
