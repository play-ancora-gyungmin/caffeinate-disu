import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let session = SessionManager(engine: SleepPrevention())
    private var status: StatusBarController?
    private var quitting = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        status = StatusBarController(session: session)
        session.onChange = { [weak self] state in
            guard let self else { return }
            if state == .startFailed {
                let alert = NSAlert()
                alert.alertStyle = .critical
                alert.messageText = String(localized: "Could not confirm sleep prevention after four attempts. Caffeinate will quit.")
                alert.addButton(withTitle: String(localized: "Quit"))
                NSApp.activate()
                alert.runModal()
                NSApp.terminate(nil)
                return
            }
            status?.refresh(state)
            if quitting && (state == .off || state == .stopFailed) {
                quitting = false
                NSApp.reply(toApplicationShouldTerminate: state != .stopFailed)
            }
        }
        session.start()
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if session.state == .startFailed { return .terminateNow }
        session.stop()
        if session.state == .off { return .terminateNow }
        quitting = true
        return .terminateLater
    }
}
