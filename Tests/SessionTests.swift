import XCTest

@MainActor
private final class FakeEngine: SleepEngine {
    var child: Process?
    var onExit: ((Int32) -> Void)?
    var checks = 0
    var readyAt = 1
    var launches = 0
    var failLaunch = false
    var stops = 0

    func start() throws {
        launches += 1
        if failLaunch { throw CocoaError(.fileNoSuchFile) }
        child = Process() // Identity only. Never launched.
    }

    func isReady() -> Bool {
        checks += 1
        return checks >= readyAt
    }
    func stop() { stops += 1 }
    func exit() {
        child = nil
        onExit?(1)
    }
}

final class SessionTests: XCTestCase {
    @MainActor
    func testBothAssertionsMustBelongToChild() async {
        let system: [String: Any] = ["AssertType": "PreventUserIdleSystemSleep", "AssertLevel": 255]
        var display: [String: Any] = ["AssertType": "PreventUserIdleDisplaySleep", "AssertLevel": 0]
        XCTAssertFalse(SleepPrevention.hasIdleAssertions(in: [10: [system, display]], pid: 10))
        display["AssertLevel"] = 255
        XCTAssertFalse(SleepPrevention.hasIdleAssertions(in: [10: [system], 11: [display]], pid: 10))
        XCTAssertTrue(SleepPrevention.hasIdleAssertions(in: [10: [system, display]], pid: 10))
    }

    @MainActor
    func testLifecycle() async {
        let engine = FakeEngine()
        let session = SessionManager(engine: engine)
        session.start()
        let first = engine.child
        session.start()
        XCTAssertTrue(first === engine.child)
        XCTAssertEqual(session.state, .running)
        engine.exit()
        XCTAssertEqual(session.state, .interrupted)
        session.start()
        session.stop()
        session.stop()
        session.start()
        XCTAssertEqual(engine.stops, 1)
        XCTAssertEqual(session.state, .stopping)
        engine.exit()
        session.stop()
        XCTAssertEqual(session.state, .off)
    }

    @MainActor
    func testStopRetry() async throws {
        let engine = FakeEngine()
        let session = SessionManager(engine: engine)
        session.start()
        session.stop()
        for _ in 0..<160 {
            if session.state == .stopFailed { break }
            try await Task.sleep(for: .milliseconds(25))
        }
        XCTAssertEqual(session.state, .stopFailed)
        XCTAssertEqual(engine.stops, 1)
        session.stop()
        XCTAssertEqual(engine.stops, 2)
        engine.exit()
        XCTAssertEqual(session.state, .off)
    }

    @MainActor
    func testStartupRetries() async throws {
        for readyAt in [4, 5] {
            let engine = FakeEngine()
            let session = SessionManager(engine: engine)
            engine.readyAt = readyAt
            session.start()
            XCTAssertEqual(session.state, .starting)
            for _ in 0..<120 {
                if session.state != .starting { break }
                try await Task.sleep(for: .milliseconds(25))
            }
            XCTAssertEqual(engine.launches, 1)
            XCTAssertEqual(engine.checks, 4)
            XCTAssertEqual(session.state, readyAt == 4 ? .running : .startFailed)
            XCTAssertEqual(engine.stops, readyAt == 4 ? 0 : 1)
        }
    }

    @MainActor
    func testCancelDuringLaunchRetry() async throws {
        let engine = FakeEngine()
        let session = SessionManager(engine: engine)
        engine.failLaunch = true
        session.start()
        session.stop()
        try await Task.sleep(for: .milliseconds(400))
        XCTAssertEqual(engine.launches, 1)
        XCTAssertEqual(session.state, .off)
    }
}
