#if os(macOS)
import AppKit
import CoreGraphics
import SwiftUI
import StrandDesign

// MARK: - Redesign / marketing demo mode (macOS)
//
// Launch with `--demo-redesign` plus an isolated store (`--demo-store-dir`) so Jacob's real OpenWhoop
// tree is never read. Optionally `--demo-capture <path>` captures the main window and quits.

enum RedesignDemoHarness {

    enum Nav: String {
        case today
        case todayLight = "today-light"
        case live
        case recovery
        case strain
        case sleep
        case trends
        case heatmaps
        case customise
        case settings
        case pairing

        static func parse(_ raw: String?) -> Nav? {
            guard let raw else { return nil }
            return Nav(rawValue: raw.lowercased())
        }
    }

  private static let demoNavKey = "--demo-nav"
  private static let storeDirKey = "--demo-store-dir"
  private static let captureKey = "--demo-capture"

  static var isActive: Bool { CommandLine.arguments.contains("--demo-redesign") }

  static var shouldSeedDemoData: Bool { isActive || AppleDemoSeeder.requested }

  static var navigation: Nav? {
    guard isActive else { return nil }
    guard let i = CommandLine.arguments.firstIndex(of: demoNavKey), i + 1 < CommandLine.arguments.count else { return nil }
    return Nav.parse(CommandLine.arguments[i + 1])
  }

  private static let demoRootFolderName = "RedesignDemo"

  /// Writable demo root inside the app sandbox (`Application Support/RedesignDemo`).
  static var sandboxDemoRoot: URL? {
    guard isActive else { return nil }
    let fm = FileManager.default
    guard let appSupport = try? fm.url(
      for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
    ) else { return nil }
    return appSupport.appendingPathComponent(demoRootFolderName, isDirectory: true)
  }

  /// Isolated `<dir>/OpenWhoop/whoop.sqlite` — never touches the production store.
  static var isolatedStoreDirectory: URL? {
    guard isActive else { return nil }
    if let i = CommandLine.arguments.firstIndex(of: storeDirKey), i + 1 < CommandLine.arguments.count {
      return URL(fileURLWithPath: CommandLine.arguments[i + 1], isDirectory: true)
    }
    if let env = ProcessInfo.processInfo.environment["NOOP_DEMO_STORE_ROOT"], !env.isEmpty {
      return URL(fileURLWithPath: env, isDirectory: true)
    }
    return sandboxDemoRoot
  }

  static var captureURL: URL? {
    guard isActive else { return nil }
    guard let i = CommandLine.arguments.firstIndex(of: captureKey), i + 1 < CommandLine.arguments.count else { return nil }
    let raw = CommandLine.arguments[i + 1]
    if raw.hasPrefix("/") {
      return URL(fileURLWithPath: raw)
    }
    guard let root = sandboxDemoRoot else { return nil }
    return root.appendingPathComponent(raw, isDirectory: false)
  }

  static var exploreDetailMetricKey: String? {
    switch navigation {
    case .recovery: return "recovery"
    case .strain: return "strain"
    default: return nil
    }
  }

  static var pairingOnly: Bool { navigation == .pairing }

  static var openTodayCustomization: Bool { navigation == .customise }

  static var focusSettingsAppearance: Bool { navigation == .settings }

  static var openHeatmapGallery: Bool { navigation == .heatmaps }

  static func applyLaunchDefaults() {
    guard isActive else { return }
    UserDefaults.standard.set(true, forKey: "noop.onboarded")
    UserDefaults.standard.set(Terms.currentVersion, forKey: "noop.acceptedTermsVersion")
    UserDefaults.standard.set(AppChangelog.currentVersion, forKey: "noop.lastSeenChangelogVersion")
    UserDefaults.standard.set(true, forKey: "noop.liquidTodayEnabled")
    #if DEBUG
    if !CommandLine.arguments.contains("--demo-hour"),
       navigation == .today || navigation == .todayLight {
      DemoDayHarness.pin(hour: 10)
    }
    #endif
    switch navigation {
    case .todayLight:
      UserDefaults.standard.set(AppearanceMode.light.rawValue, forKey: AppearanceMode.storageKey)
      UserDefaults.standard.set(CanvasTone.warm.rawValue, forKey: CanvasTone.storageKey)
    case .settings, .recovery, .strain, .sleep, .trends, .heatmaps, .customise, .live, .today, .pairing, nil:
      UserDefaults.standard.set(AppearanceMode.dark.rawValue, forKey: AppearanceMode.storageKey)
      UserDefaults.standard.set(CanvasTone.neutral.rawValue, forKey: CanvasTone.storageKey)
    }
  }

  @MainActor
  static func applyLivePresentationMocks(live: LiveState) {
    guard pairingOnly else { return }
    live.connected = true
    live.bonded = false
    live.batteryPct = 72
  }

  @MainActor
  static func applyNavigation(selection: inout NavItem?, expanded: inout Set<String>) {
    guard let nav = navigation, !pairingOnly else { return }
    switch nav {
    case .today, .todayLight, .customise:
      selection = .today
      if let g = NavGroup.group(containing: .today) { expanded.insert(g.id) }
    case .live:
      selection = .live
      if let g = NavGroup.group(containing: .live) { expanded.insert(g.id) }
    case .recovery, .strain:
      selection = .explore
      if let g = NavGroup.group(containing: .explore) { expanded.insert(g.id) }
    case .sleep:
      selection = .sleep
      if let g = NavGroup.group(containing: .sleep) { expanded.insert(g.id) }
    case .trends, .heatmaps:
      selection = .trends
      if let g = NavGroup.group(containing: .trends) { expanded.insert(g.id) }
    case .settings:
      selection = .settings
      if let g = NavGroup.group(containing: .settings) { expanded.insert(g.id) }
    case .pairing:
      break
    }
  }

  @MainActor
  static func configureWindow() {
    guard isActive else { return }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
      guard let window = NSApp.windows.first(where: { $0.isVisible && !$0.className.contains("NSPanel") }) else { return }
      let target = NSSize(width: 1440, height: 900)
      window.setContentSize(target)
      window.center()
      window.makeKeyAndOrderFront(nil)
    }
  }

  @MainActor
  static func captureAndQuitIfRequested() async {
    guard let url = captureURL else { return }
    let delay: UInt64 = {
      switch navigation {
      case .customise: return 5_500_000_000
      case .settings, .sleep: return 5_200_000_000
      case .todayLight: return 4_600_000_000
      default: return 3_800_000_000
      }
    }()
    try? await Task.sleep(nanoseconds: delay)
    captureMainWindow(to: url)
    try? await Task.sleep(nanoseconds: 200_000_000)
    NSApp.terminate(nil)
  }

  @MainActor
  private static func captureMainWindow(to url: URL) {
    guard let window = NSApp.keyWindow ?? NSApp.windows.first(where: { $0.isVisible && $0.frame.width > 400 }) else {
      NSLog("RedesignDemoHarness: no window to capture")
      return
    }
    let wid = CGWindowID(window.windowNumber)
    guard let cg = CGWindowListCreateImage(.null, .optionIncludingWindow, wid, [.boundsIgnoreFraming, .bestResolution]) else {
      NSLog("RedesignDemoHarness: CGWindowListCreateImage failed")
      return
    }
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else { return }
  do {
      try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
      try data.write(to: url)
      NSLog("RedesignDemoHarness: wrote \(url.path)")
    } catch {
      NSLog("RedesignDemoHarness: capture write failed — \(error)")
    }
  }
}

#endif