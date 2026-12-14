import XCTest

final class AppBundleTests: XCTestCase {
    func testMenuBarBundle() throws {
        let products = Bundle(for: Self.self).bundleURL.deletingLastPathComponent()
        let app = try XCTUnwrap(Bundle(url: products.appendingPathComponent("Caffeinate.app")))
        XCTAssertEqual(app.bundleIdentifier, "local.ancora.caffeinate")
        XCTAssertEqual(app.object(forInfoDictionaryKey: "LSUIElement") as? Bool, true)
        let executable = try XCTUnwrap(app.executableURL)
        XCTAssertTrue(FileManager.default.isExecutableFile(atPath: executable.path))
    }
}
