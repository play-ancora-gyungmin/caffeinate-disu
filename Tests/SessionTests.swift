import XCTest

@MainActor
private final class FakeEngine: SleepEngine {
    var child: Process?
    var onExit: ((Int32) -> Void)?
    var ready = true
    var failLaunch = false
    var stops = 0

    func start() throws {
        if failLaunch { throw CocoaError(.fileNoSuchFile) }
        child = Process() // Identity only. Never launched.
    }

    func isReady() -> Bool { ready }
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
        engine.failLaunch = true
        session.start()
        XCTAssertEqual(session.state, .startFailed)
        engine.failLaunch = false
        session.start()
        let first = engine.child
        session.start()
        XCTAssertTrue(first === engine.child)
        XCTAssertEqual(session.state, .running)
        engine.exit()
        XCTAssertEqual(session.state, .startFailed)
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
    func testMissingAssertionsAndStopRetry() async throws {
        let engine = FakeEngine()
        let session = SessionManager(engine: engine)
        engine.ready = false
        session.start()
        XCTAssertEqual(session.state, .starting)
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
}
