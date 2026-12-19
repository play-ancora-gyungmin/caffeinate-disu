import Foundation
import IOKit.pwr_mgt

@MainActor
final class SleepPrevention: SleepEngine {
    private(set) var child: Process?
    var onExit: ((Int32) -> Void)?

    func start() throws {
        guard child == nil else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = ["-disu", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        process.terminationHandler = { [weak self] process in
            DispatchQueue.main.async {
                guard let self, self.child === process else { return }
                self.child = nil
                self.onExit?(process.terminationStatus)
            }
        }
        try process.run()
        child = process
    }

    func isReady() -> Bool {
        guard let child, child.isRunning else { return false }
        var result: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&result) == kIOReturnSuccess,
              let assertions = result?.takeRetainedValue() else { return false }
        return Self.hasIdleAssertions(in: assertions as NSDictionary, pid: child.processIdentifier)
    }

    static func hasIdleAssertions(in assertions: NSDictionary, pid: Int32) -> Bool {
        guard let owned = assertions[NSNumber(value: pid)] as? [[String: Any]] else { return false }
        let types = owned.compactMap { assertion -> String? in
            guard assertion[kIOPMAssertionLevelKey] as? Int == kIOPMAssertionLevelOn else { return nil }
            return assertion[kIOPMAssertionTypeKey] as? String
        }
        return types.contains(kIOPMAssertionTypePreventUserIdleSystemSleep)
            && types.contains(kIOPMAssertionTypePreventUserIdleDisplaySleep)
    }

    func stop() {
        if let child, child.isRunning { child.terminate() }
    }
}
