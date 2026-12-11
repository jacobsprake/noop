#if DEBUG && os(macOS)
import AppKit
import SwiftUI
import StrandDesign

// ImageRenderer fixtures for post-redesign documentation shots (no live strap / DB required).

enum RedesignScreenshotHarness {
    /// Writable under the app sandbox; copy to Desktop via `scripts/capture-redesign-screenshots.sh`.
    /// Writes under the app’s Caches directory (sandbox-safe). `scripts/capture-redesign-screenshots.sh` copies to Desktop.
    static var outputDirectory: URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("NOOP-Redesign-Screenshots", isDirectory: true)
    }

    /// Last successful capture location (for shell copy). Nil until `captureAll()` finishes.
    static private(set) var lastOutputDirectory: URL?

    @MainActor
    static func captureAll() throws -> [URL] {
        StrandBundledTypography.install()
        let dir = outputDirectory
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        lastOutputDirectory = dir
        var urls: [URL] = []
        urls.append(try render(name: "01-Today-Dark", view: todayPreview.colorScheme(.dark)))
        urls.append(try render(name: "02-Live-Dark", view: livePreview.colorScheme(.dark)))
        urls.append(try render(name: "03-Recovery-Dark", view: recoveryDetailPreview.colorScheme(.dark)))
        urls.append(try render(name: "04-Strain-Dark", view: strainDetailPreview.colorScheme(.dark)))
        urls.append(try render(name: "05-Sleep-Dark", view: sleepStagesPreview.colorScheme(.dark)))
        urls.append(try render(name: "06-Trends-Dark", view: trendsPreview.colorScheme(.dark)))
        urls.append(try render(name: "07-Customise-Dark", view: customisePreview.colorScheme(.dark)))
        urls.append(try render(name: "08-Settings-Appearance-Dark", view: appearanceSettingsPreview.colorScheme(.dark)))
        urls.append(try render(name: "09-Settings-Appearance-Light", view: appearanceSettingsPreview
            .canvasTone(CanvasTone.warm.rawValue)
            .colorScheme(.light)))
        urls.append(try render(name: "10-Pairing-Dark", view: pairingPreview.colorScheme(.dark)))
        return urls
    }

    @MainActor
    private static func render<V: View>(name: String, view: V, size: CGSize = CGSize(width: 1100, height: 720)) throws -> URL {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = 2
        guard let cg = renderer.cgImage else {
            throw NSError(domain: "RedesignScreenshotHarness", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "ImageRenderer failed for \(name)"])
        }
        let url = outputDirectory.appendingPathComponent("\(name).png")
        let rep = NSBitmapImageRep(cgImage: cg)
        guard let data = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "RedesignScreenshotHarness", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "PNG encode failed for \(name)"])
        }
        try data.write(to: url)
        return url
    }

    // MARK: - Fixtures

    static var todayPreview: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("TODAY")
                .font(StrandFont.overline)
                .foregroundStyle(StrandPalette.textTertiary)
            HStack(spacing: 16) {
                scoreVessel(title: "Charge", value: 72, tint: StrandPalette.chargeColor)
                scoreVessel(title: "Effort", value: 48, tint: StrandPalette.effortColor)
                scoreVessel(title: "Rest", value: 81, tint: StrandPalette.restColor)
            }
            PremiumInsightCard(
                headline: "Ready for moderate work",
                bodyText: "Charge is in a healthy band. Effort is moderate — leave room for an evening wind-down.",
                domain: .charge
            )
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var livePreview: some View {
        ZStack {
            PremiumLiveBackdrop(tint: StrandPalette.metricRose)
            VStack(spacing: 12) {
                Text("62")
                    .font(StrandFont.rounded(88, weight: .bold))
                    .foregroundStyle(StrandPalette.textPrimary)
                Text("BPM")
                    .font(StrandFont.overline)
                    .foregroundStyle(StrandPalette.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(StrandPalette.surfaceBase)
    }

    static var recoveryDetailPreview: some View {
        PremiumMetricDetailHero(kind: .recovery(score: 78,
                                                asOf: String(localized: "as of Friday, 5 December")))
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var strainDetailPreview: some View {
        PremiumMetricDetailHero(kind: .strain(displayValue: 11.4, scaleMax: 21,
                                            asOf: String(localized: "as of Friday, 5 December")))
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var sleepStagesPreview: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Stage breakdown")
                .font(StrandFont.overline)
                .foregroundStyle(StrandPalette.textTertiary)
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(StrandPalette.surfaceInset)
                .frame(height: 160)
                .overlay {
                    Text("Hypnogram")
                        .font(StrandFont.footnote)
                        .foregroundStyle(StrandPalette.textTertiary)
                }
            PremiumSleepStagesInsight(restorativeMinutes: 142, asleepMinutes: 402)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var trendsPreview: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TRENDS")
                .font(StrandFont.overline)
                .foregroundStyle(StrandPalette.textTertiary)
            TrendChart(
                points: (0..<14).map { i in
                    let vals = [58.0, 60, 55, 62, 59, 61, 57, 63, 58, 60, 56, 64, 59, 62]
                    return TrendPoint(
                        date: Calendar.current.date(byAdding: .day, value: -13 + i, to: Date()) ?? Date(),
                        value: vals[i]
                    )
                },
                gradient: StrandPalette.recoveryGradient,
                typicalRange: 54...62,
                height: 200
            )
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var customisePreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("YOUR CARDS")
                .font(StrandFont.overline)
                .foregroundStyle(StrandPalette.textTertiary)
            HStack {
                DashboardCardCustomizationPreview(card: .stress)
                Spacer()
                Toggle(isOn: .constant(true)) { EmptyView() }
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
            HStack {
                DashboardCardCustomizationPreview(card: .hrv)
                Spacer()
                Toggle(isOn: .constant(true)) { EmptyView() }
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var appearanceSettingsPreview: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Appearance")
                .font(StrandFont.title2)
                .foregroundStyle(StrandPalette.textPrimary)
            PremiumAppearanceModePicker(selection: .constant(.dark))
            PremiumThemeSwatchRow(selection: .constant(.mint), onApply: { _ in })
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(StrandPalette.surfaceBase)
    }

    static var pairingPreview: some View {
        PairingConnectionHero(
            phase: .scanning,
            detail: "Keep your strap nearby. NOOP only talks to your Mac over Bluetooth — nothing is uploaded."
        )
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(StrandPalette.surfaceBase)
    }

    private static func scoreVessel(title: String, value: Int, tint: Color) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .strokeBorder(StrandPalette.surfaceInset, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: CGFloat(value) / 100)
                    .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(value)")
                    .font(StrandFont.rounded(28, weight: .bold))
                    .foregroundStyle(StrandPalette.textPrimary)
            }
            .frame(width: 96, height: 96)
            Text(title.uppercased())
                .font(StrandFont.overline)
                .foregroundStyle(StrandPalette.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

#endif