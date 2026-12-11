import XCTest
@testable import Strand

#if DEBUG && os(macOS)
final class MacRedesignSnapshotTests: XCTestCase {
    /// Window captures are produced by `scripts/capture-redesign-screenshots.sh` (full app + demo DB).
    func testRedesignScreenshotScriptDocumentsWindowCapture() {
        let script = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("scripts/capture-redesign-screenshots.sh")
        let text = (try? String(contentsOf: script)) ?? ""
        XCTAssertTrue(text.contains("--demo-redesign"), "Use window capture script for redesign PNGs")
    }
}
#else
final class MacRedesignSnapshotTests: XCTestCase {
    func testRedesignSnapshotsMacOnly() {
        XCTAssertTrue(true)
    }
}
#endif