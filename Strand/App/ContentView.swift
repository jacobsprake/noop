import SwiftUI
import StrandDesign

/// Root — the sidebar shell, with the first-run onboarding/pairing wizard overlaid until complete,
/// and a "What's New" changelog sheet shown automatically after an update.
struct ContentView: View {
    @AppStorage("noop.onboarded") private var onboarded = false
    @AppStorage("noop.lastSeenChangelogVersion") private var lastSeenChangelog = ""
    @AppStorage("noop.acceptedTermsVersion") private var acceptedTerms = ""
    /// Local timestamp of the last terms acceptance — the on-device consent record (version + when).
    @AppStorage("noop.acceptedTermsAt") private var acceptedTermsAt = ""
    @State private var showWhatsNew = false

    var body: some View {
        #if os(macOS)
        if RedesignDemoHarness.pairingOnly {
            OnboardingWizard(onFinished: { })
                .onAppear { RedesignDemoHarness.configureWindow() }
                .task { await RedesignDemoHarness.captureAndQuitIfRequested() }
        } else {
            redesignRoot
        }
        #else
        redesignRoot
        #endif
    }

    private var demoGatesBypassed: Bool {
        #if os(macOS)
        return RedesignDemoHarness.isActive
        #else
        return false
        #endif
    }

    @ViewBuilder private var redesignRoot: some View {
        ZStack {
            RootView()
            if !demoGatesBypassed, !onboarded {
                OnboardingWizard(onFinished: {
                    onboarded = true
                    lastSeenChangelog = AppChangelog.currentVersion
                })
                .transition(.opacity)
                .zIndex(1)
            }
            if !demoGatesBypassed, acceptedTerms != Terms.currentVersion {
                TermsGateView(onAccept: {
                    acceptedTermsAt = ISO8601DateFormatter().string(from: Date())
                    acceptedTerms = Terms.currentVersion
                })
                .transition(.opacity)
                .zIndex(2)
            }
        }
        .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.42), value: onboarded)
        .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.42), value: acceptedTerms)
        .sheet(isPresented: $showWhatsNew) {
            WhatsNewView(onClose: {
                lastSeenChangelog = AppChangelog.currentVersion
                showWhatsNew = false
            })
        }
        .onAppear {
            if demoGatesBypassed { return }
            showWhatsNewIfDue()
            UpdateStore.shared.seedWhatsNewIfNeeded()
            if onboarded && acceptedTerms == Terms.currentVersion {
                UpdateWatch.runIfDue(currentVersion: UpdateWatch.installedVersion, sideloadHint: false)
            }
        }
        .onChangeCompat(of: acceptedTerms) { _ in showWhatsNewIfDue() }
    }

    private func showWhatsNewIfDue() {
        if demoGatesBypassed { return }
        if onboarded && acceptedTerms == Terms.currentVersion
            && lastSeenChangelog != AppChangelog.currentVersion {
            showWhatsNew = true
        }
    }
}