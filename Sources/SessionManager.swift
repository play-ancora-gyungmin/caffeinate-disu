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
    enum State { case off, starting, running, stopping, interrupted, startFailed, stopFailed }
    private var retry: Task<Void, Never>?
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
            case .starting, .startFailed: break
            default:
                log.error("caffeinate exited unexpectedly (status \(status))")
                state = .interrupted
            }
        }
    }

    func start() {
        guard state == .off || state == .interrupted else { return }
        state = .starting
        checkStart(retries: 3)
    }

    private func checkStart(retries: Int) {
        do {
            if engine.child == nil { try engine.start() }
            if engine.isReady() {
                state = .running
                return
            }
        } catch {
            log.error("Launch failed: \(error.localizedDescription, privacy: .public)")
        }

        guard retries > 0 else {
            log.error("Could not confirm sleep prevention after four attempts")
            engine.stop()
            state = .startFailed
            return
        }
        retry = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(300)) }
            catch { return }
            self?.checkStart(retries: retries - 1)
        }
    }

    func stop() {
        guard state != .stopping else { return }
        retry?.cancel()
        guard let child = engine.child else {
            state = .off
            return
        }
        state = .stopping
        engine.stop()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, engine.child === child else { return }
            log.error("Stop timed out for PID \(child.processIdentifier)")
            state = .stopFailed
        }
    }
}
