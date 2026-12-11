import Foundation

/// Single source of truth for project identity and attribution. Deliberately
/// contains no author/AI identifiers so the public repo can stay anonymous.
enum ProjectInfo {
    /// Staging macOS build keeps the NOOP bundle id + OpenWhoop store path but surfaces as Arken.
    private static let arkenStagingBundleID = "com.noopapp.noop.staging"

    static var isArkenMacBuild: Bool {
        #if os(macOS)
        Bundle.main.bundleIdentifier == arkenStagingBundleID
        #else
        false
        #endif
    }

    static var appName: String { isArkenMacBuild ? "Arken" : "NOOP" }

    static var tagline: String {
        isArkenMacBuild
            ? "Your strap. Your data. Your machine. Local-first, no cloud."
            : "Your strap. Your data. Your machine. Local-first, no cloud."
    }

    static let version = "0.1.0"
    /// Public contact for questions, feedback, bug reports. Baked into every platform.
    static let contactEmail = "thenoopapp@gmail.com"

    /// Credit for the upstream NOOP project (licence unchanged).
    static let noopCreditLine =
        "Based on NOOP — a local-first WHOOP client. Licensed under PolyForm Noncommercial 1.0.0."

    /// Open-source reverse-engineering this is built on.
    static let attributions: [(repo: String, note: String)] = [
        ("johnmiddleton12/my-whoop", "WHOOP 4.0 BLE protocol"),
        ("b-nnett/goose", "WHOOP 5.0 BLE protocol"),
    ]
}