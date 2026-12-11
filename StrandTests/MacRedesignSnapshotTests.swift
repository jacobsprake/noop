import XCTest
@testable import Strand

#if DEBUG && os(macOS)
final class MacRedesignSnapshotTests: XCTestCase {
    @MainActor
    func testWriteRedesignScreenshotsToDesktop() throws {
        let urls = try RedesignScreenshotHarness.captureAll()
        XCTAssertGreaterThanOrEqual(urls.count, 10)
        for url in urls {
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), "Missing \(url.lastPathComponent)")
            let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
            let bytes = (attrs[.size] as? NSNumber)?.intValue ?? 0
            XCTAssertGreaterThan(bytes, 8_000, "\(url.lastPathComponent) looks too small")
        }
    }
}
#else
final class MacRedesignSnapshotTests: XCTestCase {
    func testRedesignSnapshotsMacOnly() {
        XCTAssertTrue(true)
    }
}
#endif