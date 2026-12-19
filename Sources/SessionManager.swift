import Foundation
import OSLog

@MainActor
protocol SleepEngine: AnyObject {
    var child: Process? { get }
    var onExit: ((Int32) -> Void)? { get set }
    func start() throws
    func isReady() -> Bool
    func stop()
}

@MainActor
final class SessionManager {
    enum State { case off, starting, running, stopping, rollingBack, startFailed, stopFailed }
    private let engine: SleepEngine
    private let log = Logger(subsystem: "local.ancora.caffeinate", category: "Session")
    var onChange: ((State) -> Void)?
    private(set) var state = State.off {
        didSet { onChange?(state) }
    }

    init(engine: SleepEngine) {
        self.engine = engine
        engine.onExit = { [weak self] status in
            guard let self else { return }
            switch state {
            case .stopping, .stopFailed: state = .off
            case .rollingBack: state = .startFailed
            default:
                log.error("caffeinate exited unexpectedly (status \(status))")
                state = .startFailed
            }
        }
    }

    func start() {
        guard state == .off || state == .startFailed, engine.child == nil else { return }
        do {
            try engine.start()
            state = .starting
            checkStart(20)
        } catch {
            log.error("Launch failed: \(error.localizedDescription, privacy: .public)")
            state = .startFailed
        }
    }

    private func checkStart(_ remaining: Int) {
        guard state == .starting, let child = engine.child else { return }
        if engine.isReady() {
            state = .running
        } else if remaining == 0 {
            log.error("Missing idle assertions for PID \(child.processIdentifier)")
            stop(afterFailedStart: true)
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                guard self?.engine.child === child else { return }
                self?.checkStart(remaining - 1)
            }
        }
    }

    func stop(afterFailedStart: Bool = false) {
        guard state != .stopping, state != .rollingBack else { return }
        guard let child = engine.child else {
            state = .off
            return
        }
        state = afterFailedStart ? .rollingBack : .stopping
        engine.stop()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, engine.child === child else { return }
            log.error("Stop timed out for PID \(child.processIdentifier)")
            state = .stopFailed
        }
    }
}
